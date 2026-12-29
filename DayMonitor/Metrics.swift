import Darwin
import Foundation
import UIKit

/// 一次采样得到的整机数据。
struct MetricSnapshot {
    var cpuPercent: Double?
    var memoryUsed: UInt64 = 0
    var memoryTotal: UInt64 = 0
    var appMemory: UInt64 = 0
    var diskTotal: UInt64 = 0
    var diskFree: UInt64 = 0
    var batteryLevel: Float = -1
    var batteryState: UIDevice.BatteryState = .unknown
    var downRate: Double = 0
    var upRate: Double = 0
    var thermalState: ProcessInfo.ThermalState = .nominal
    var uptime: TimeInterval = 0

    static let empty = MetricSnapshot()

    var memoryPercent: Double {
        guard memoryTotal > 0 else { return 0 }
        return Double(memoryUsed) / Double(memoryTotal) * 100
    }

    var diskUsed: UInt64 {
        diskTotal > diskFree ? diskTotal - diskFree : 0
    }

    var diskPercent: Double {
        guard diskTotal > 0 else { return 0 }
        return Double(diskUsed) / Double(diskTotal) * 100
    }
}

/// 历史记录点，用于曲线图和后台采样落盘。
struct HistoryPoint: Identifiable, Codable, Equatable {
    var id: UUID
    var date: Date
    var cpu: Double?
    var memoryPercent: Double
    var batteryLevel: Double?
    var downRate: Double
    var upRate: Double

    init(
        id: UUID = UUID(),
        date: Date,
        cpu: Double?,
        memoryPercent: Double,
        batteryLevel: Double?,
        downRate: Double,
        upRate: Double
    ) {
        self.id = id
        self.date = date
        self.cpu = cpu
        self.memoryPercent = memoryPercent
        self.batteryLevel = batteryLevel
        self.downRate = downRate
        self.upRate = upRate
    }

    init(snapshot: MetricSnapshot, date: Date = Date()) {
        self.init(
            date: date,
            cpu: snapshot.cpuPercent,
            memoryPercent: snapshot.memoryPercent,
            batteryLevel: snapshot.batteryLevel >= 0 ? Double(snapshot.batteryLevel) : nil,
            downRate: snapshot.downRate,
            upRate: snapshot.upRate
        )
    }
}

struct NetworkBytes {
    var received: UInt64
    var sent: UInt64
}

struct CPUTicks {
    var user: UInt64
    var system: UInt64
    var nice: UInt64
    var idle: UInt64
}

/// 读取系统公开接口能提供的整机数据。
enum SystemMetrics {
    private static let modelNames: [String: String] = [
        "iPhone11,2": "iPhone XS",
        "iPhone11,4": "iPhone XS Max",
        "iPhone11,6": "iPhone XS Max",
        "iPhone11,8": "iPhone XR",
        "iPhone12,1": "iPhone 11",
        "iPhone12,3": "iPhone 11 Pro",
        "iPhone12,5": "iPhone 11 Pro Max",
        "iPhone12,8": "iPhone SE (2nd)",
        "iPhone13,1": "iPhone 12 mini",
        "iPhone13,2": "iPhone 12",
        "iPhone13,3": "iPhone 12 Pro",
        "iPhone13,4": "iPhone 12 Pro Max",
        "iPhone14,2": "iPhone 13 Pro",
        "iPhone14,3": "iPhone 13 Pro Max",
        "iPhone14,4": "iPhone 13 mini",
        "iPhone14,5": "iPhone 13",
        "iPhone14,6": "iPhone SE (3rd)",
        "iPhone14,7": "iPhone 14",
        "iPhone14,8": "iPhone 14 Plus",
        "iPhone15,2": "iPhone 14 Pro",
        "iPhone15,3": "iPhone 14 Pro Max",
        "iPhone15,4": "iPhone 15",
        "iPhone15,5": "iPhone 15 Plus",
        "iPhone16,1": "iPhone 15 Pro",
        "iPhone16,2": "iPhone 15 Pro Max",
        "iPhone17,1": "iPhone 16 Pro",
        "iPhone17,2": "iPhone 16 Pro Max",
        "iPhone17,3": "iPhone 16",
        "iPhone17,4": "iPhone 16 Plus",
        "iPhone17,5": "iPhone 16e",
    ]

    static func machineIdentifier() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)
        return withUnsafePointer(to: &systemInfo.machine) { pointer in
            pointer.withMemoryRebound(to: CChar.self, capacity: 256) { cString in
                String(cString: cString)
            }
        }
    }

    static func friendlyModelName() -> String {
        let identifier = machineIdentifier()
        return modelNames[identifier] ?? identifier
    }

    /// 整机 CPU 使用率所需的累计 tick。第一次调用只建立基线。
    static func readCPUTicks() -> CPUTicks? {
        var cpuCount: natural_t = 0
        var info: processor_info_array_t?
        var infoCount: mach_msg_type_number_t = 0

        let result = host_processor_info(
            mach_host_self(),
            PROCESSOR_CPU_LOAD_INFO,
            &cpuCount,
            &info,
            &infoCount
        )
        guard result == KERN_SUCCESS, let info = info else { return nil }
        defer {
            let size = vm_size_t(infoCount) * vm_size_t(MemoryLayout<integer_t>.stride)
            vm_deallocate(mach_task_self_, vm_address_t(bitPattern: info), size)
        }

        var user: UInt64 = 0
        var system: UInt64 = 0
        var nice: UInt64 = 0
        var idle: UInt64 = 0
        let stride = Int(CPU_STATE_MAX)
        let count = Int(cpuCount)

        for index in 0..<count {
            let base = index * stride
            guard base + stride <= Int(infoCount) else { break }
            user += UInt64(info[base + Int(CPU_STATE_USER)])
            system += UInt64(info[base + Int(CPU_STATE_SYSTEM)])
            nice += UInt64(info[base + Int(CPU_STATE_NICE)])
            idle += UInt64(info[base + Int(CPU_STATE_IDLE)])
        }

        return CPUTicks(user: user, system: system, nice: nice, idle: idle)
    }

    /// 整机内存占用：active + wired + compressed。
    static func memoryUsage() -> (used: UInt64, total: UInt64)? {
        var stats = vm_statistics64_data_t()
        var count = mach_msg_type_number_t(
            MemoryLayout<vm_statistics64_data_t>.stride / MemoryLayout<integer_t>.stride
        )
        let result = withUnsafeMutablePointer(to: &stats) { statsPointer -> kern_return_t in
            statsPointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { intPointer in
                host_statistics64(mach_host_self(), HOST_VM_INFO64, intPointer, &count)
            }
        }
        guard result == KERN_SUCCESS else { return nil }

        let pageSize = UInt64(getpagesize())
        let active = UInt64(stats.active_count) * pageSize
        let wired = UInt64(stats.wire_count) * pageSize
        let compressed = UInt64(stats.compressor_page_count) * pageSize
        let total = ProcessInfo.processInfo.physicalMemory
        let used = min(active + wired + compressed, total)
        return (used, total)
    }

    /// 本 App 的物理内存占用（phys_footprint）。
    static func appMemoryFootprint() -> UInt64 {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(
            MemoryLayout<task_vm_info_data_t>.stride / MemoryLayout<natural_t>.stride
        )
        let result = withUnsafeMutablePointer(to: &info) { infoPointer -> kern_return_t in
            infoPointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { intPointer in
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), intPointer, &count)
            }
        }
        guard result == KERN_SUCCESS else { return 0 }
        return UInt64(info.phys_footprint)
    }

    static func diskUsage() -> (total: UInt64, free: UInt64)? {
        let url = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true)
        let keys: [URLResourceKey] = [.volumeTotalCapacityKey, .volumeAvailableCapacityForImportantUsageKey]
        guard let values = try? url.resourceValues(forKeys: Set(keys)) else { return nil }
        let total = values.volumeTotalCapacity ?? 0
        let free = values.volumeAvailableCapacityForImportantUsage ?? 0
        return (UInt64(total), UInt64(max(0, free)))
    }

    /// 所有物理网卡（Wi-Fi en*、蜂窝 pdp_ip*）的累计收发字节。
    static func networkBytes() -> NetworkBytes {
        var received: UInt64 = 0
        var sent: UInt64 = 0
        var interfaceList: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&interfaceList) == 0, let first = interfaceList else {
            return NetworkBytes(received: 0, sent: 0)
        }
        defer { freeifaddrs(interfaceList) }

        var pointer: UnsafeMutablePointer<ifaddrs>? = first
        while let current = pointer {
            let interface = current.pointee
            if let address = interface.ifa_addr,
               address.pointee.sa_family == UInt8(AF_LINK),
               let dataPointer = interface.ifa_data {
                let name = String(cString: interface.ifa_name)
                if name.hasPrefix("en") || name.hasPrefix("pdp_ip") {
                    let data = dataPointer.assumingMemoryBound(to: if_data.self).pointee
                    received += UInt64(data.ifi_ibytes)
                    sent += UInt64(data.ifi_obytes)
                }
            }
            pointer = interface.ifa_next
        }
        return NetworkBytes(received: received, sent: sent)
    }
}

/// 维护采样状态（CPU tick 差值、网络字节差值），生成一次完整快照。
final class MetricsCollector {
    private var previousCPU: CPUTicks?
    private var previousNetwork: (bytes: NetworkBytes, date: Date)?

    func sample() -> MetricSnapshot? {
        var snapshot = MetricSnapshot()
        let processInfo = ProcessInfo.processInfo

        snapshot.uptime = processInfo.systemUptime
        snapshot.thermalState = processInfo.thermalState

        if let ticks = SystemMetrics.readCPUTicks() {
            if let previous = previousCPU {
                let user = ticks.user >= previous.user ? ticks.user - previous.user : 0
                let system = ticks.system >= previous.system ? ticks.system - previous.system : 0
                let nice = ticks.nice >= previous.nice ? ticks.nice - previous.nice : 0
                let idle = ticks.idle >= previous.idle ? ticks.idle - previous.idle : 0
                let total = user + system + nice + idle
                if total > 0 {
                    snapshot.cpuPercent = Double(user + system + nice) / Double(total) * 100
                }
            }
            previousCPU = ticks
        }

        if let memory = SystemMetrics.memoryUsage() {
            snapshot.memoryUsed = memory.used
            snapshot.memoryTotal = memory.total
        } else {
            snapshot.memoryTotal = processInfo.physicalMemory
        }
        snapshot.appMemory = SystemMetrics.appMemoryFootprint()

        if let disk = SystemMetrics.diskUsage() {
            snapshot.diskTotal = disk.total
            snapshot.diskFree = disk.free
        }

        let battery: (level: Float, state: UIDevice.BatteryState)
        if Thread.isMainThread {
            battery = (level: UIDevice.current.batteryLevel, state: UIDevice.current.batteryState)
        } else {
            battery = DispatchQueue.main.sync {
                (level: UIDevice.current.batteryLevel, state: UIDevice.current.batteryState)
            }
        }
        snapshot.batteryLevel = battery.level
        snapshot.batteryState = battery.state

        let network = SystemMetrics.networkBytes()
        let now = Date()
        if let previous = previousNetwork {
            let elapsed = max(now.timeIntervalSince(previous.date), 0.001)
            let received = network.received >= previous.bytes.received
                ? network.received - previous.bytes.received
                : 0
            let sent = network.sent >= previous.bytes.sent
                ? network.sent - previous.bytes.sent
                : 0
            snapshot.downRate = Double(received) / elapsed
            snapshot.upRate = Double(sent) / elapsed
        }
        previousNetwork = (network: network, date: now)

        return snapshot
    }
}

/// 历史记录的本地持久化（Application Support 下的 JSON 文件）。
enum HistoryStore {
    private static let lock = NSLock()
    static let maxCount = 720

    private static var directoryURL: URL {
        let url = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    private static var fileURL: URL {
        directoryURL.appendingPathComponent("monitor-history.json")
    }

    static func load() -> [HistoryPoint] {
        lock.lock()
        defer { lock.unlock() }
        return loadUnlocked()
    }

    private static func loadUnlocked() -> [HistoryPoint] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode([HistoryPoint].self, from: data)) ?? []
    }

    static func save(_ points: [HistoryPoint]) {
        lock.lock()
        defer { lock.unlock() }
        writeUnlocked(points)
    }

    static func append(_ point: HistoryPoint) {
        lock.lock()
        defer { lock.unlock() }
        var points = loadUnlocked()
        points.append(point)
        if points.count > maxCount {
            points.removeFirst(points.count - maxCount)
        }
        writeUnlocked(points)
    }

    private static func writeUnlocked(_ points: [HistoryPoint]) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(points) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
