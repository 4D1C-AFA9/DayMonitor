import Charts
import SwiftUI

enum ChartMetric: String, Identifiable {
    case cpu
    case memory

    var id: String { rawValue }
}

struct DashboardView: View {
    @StateObject private var model = MonitorModel()
    @Environment(\.scenePhase) private var scenePhase
    @State private var chartMetric: ChartMetric = .cpu

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    LazyVGrid(columns: columns, spacing: 12) {
                        batteryCard
                        cpuCard
                        memoryCard
                        diskCard
                        networkCard
                        thermalCard
                    }
                    historyCard
                    Text("每秒刷新。CPU、内存为整机口径；GPU、温度、电池健康等系统未开放，App 无法读取。")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("设备监测")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        model.showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("设置")
                }
            }
            .sheet(isPresented: $model.showingSettings) {
                SettingsView(model: model)
            }
        }
        .onAppear {
            BackgroundSampler.scheduleIfNeeded()
            model.tick()
        }
        .onChange(of: scenePhase) { phase in
            if phase == .background {
                BackgroundSampler.scheduleIfNeeded()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(SystemMetrics.friendlyModelName())
                .font(.title2.bold())
            Text("\(UIDevice.current.systemName) \(UIDevice.current.systemVersion) · 运行 \(formatUptime(model.snapshot.uptime))")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var batteryCard: some View {
        let snapshot = model.snapshot
        return MetricCard(
            title: "电池",
            symbol: batterySymbol,
            value: snapshot.batteryLevel >= 0 ? "\(Int(snapshot.batteryLevel * 100))%" : "--",
            detail: batteryDetail,
            progress: snapshot.batteryLevel >= 0 ? Double(snapshot.batteryLevel) : nil,
            tint: batteryTint
        )
    }

    private var cpuCard: some View {
        let cpu = model.snapshot.cpuPercent
        return MetricCard(
            title: "CPU",
            symbol: "cpu",
            value: cpu.map { String(format: "%.0f%%", $0) } ?? "--",
            detail: "整机实时占用",
            progress: cpu.map { $0 / 100 },
            tint: .blue
        )
    }

    private var memoryCard: some View {
        let snapshot = model.snapshot
        return MetricCard(
            title: "内存",
            symbol: "memorychip",
            value: formatBytes(Double(snapshot.memoryUsed)),
            detail: "共 \(formatBytes(Double(snapshot.memoryTotal))) · 本 App \(formatBytes(Double(snapshot.appMemory)))",
            progress: snapshot.memoryPercent / 100,
            tint: .indigo
        )
    }

    private var diskCard: some View {
        let snapshot = model.snapshot
        return MetricCard(
            title: "存储",
            symbol: "internaldrive",
            value: formatBytes(Double(snapshot.diskUsed)),
            detail: "共 \(formatBytes(Double(snapshot.diskTotal))) · 可用 \(formatBytes(Double(snapshot.diskFree)))",
            progress: snapshot.diskPercent / 100,
            tint: .orange
        )
    }

    private var networkCard: some View {
        let snapshot = model.snapshot
        return MetricCard(
            title: "网络",
            symbol: "arrow.up.arrow.down",
            value: "↓ \(formatRate(snapshot.downRate))",
            detail: "↑ \(formatRate(snapshot.upRate))",
            progress: nil,
            tint: .teal
        )
    }

    private var thermalCard: some View {
        MetricCard(
            title: "热状态",
            symbol: "thermometer.medium",
            value: thermalText,
            detail: "系统性能限制等级",
            progress: nil,
            tint: thermalTint
        )
    }

    private var historyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("历史")
                    .font(.headline)
                Spacer()
                Picker("指标", selection: $chartMetric) {
                    Text("CPU").tag(ChartMetric.cpu)
                    Text("内存").tag(ChartMetric.memory)
                }
                .pickerStyle(.segmented)
                .frame(width: 150)
            }

            if chartPoints.isEmpty {
                Text("暂无记录，每 60 秒自动记录一次")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 120)
            } else {
                Chart(chartPoints) { point in
                    AreaMark(
                        x: .value("时间", point.date),
                        y: .value("占用", chartValue(point))
                    )
                    .foregroundStyle(Color.accentColor.opacity(0.12))
                    LineMark(
                        x: .value("时间", point.date),
                        y: .value("占用", chartValue(point))
                    )
                    .foregroundStyle(Color.accentColor)
                }
                .chartYScale(domain: 0.0...100.0)
                .frame(height: 170)
            }
        }
        .padding(16)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
    }

    private var chartPoints: [HistoryPoint] {
        Array(model.history.suffix(120))
    }

    private func chartValue(_ point: HistoryPoint) -> Double {
        switch chartMetric {
        case .cpu:
            return point.cpu ?? 0
        case .memory:
            return point.memoryPercent
        }
    }

    private var batterySymbol: String {
        let level = model.snapshot.batteryLevel
        if level < 0 { return "battery.0" }
        if level >= 0.875 { return "battery.100" }
        if level >= 0.625 { return "battery.75" }
        if level >= 0.375 { return "battery.50" }
        if level >= 0.125 { return "battery.25" }
        return "battery.0"
    }

    private var batteryDetail: String {
        let state = model.snapshot.batteryState
        if state == .charging { return "充电中" }
        if state == .full { return "已充满" }
        if state == .unplugged { return "未充电" }
        return "状态未知"
    }

    private var batteryTint: Color {
        let level = model.snapshot.batteryLevel
        if level >= 0, level < 0.2 { return .red }
        return .green
    }

    private var thermalText: String {
        let state = model.snapshot.thermalState
        if state == .critical { return "严重过热" }
        if state == .serious { return "过热" }
        if state == .fair { return "偏热" }
        return "正常"
    }

    private var thermalTint: Color {
        let state = model.snapshot.thermalState
        if state == .critical { return .red }
        if state == .serious { return .orange }
        if state == .fair { return .yellow }
        return .green
    }
}

struct MetricCard: View {
    let title: String
    let symbol: String
    let value: String
    let detail: String
    let progress: Double?
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(tint)
                Text(title)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
            }
            Text(value)
                .font(.title3.bold())
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            if let progress = progress {
                ProgressView(value: min(max(progress, 0), 1))
                    .tint(tint)
            }
            Text(detail)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
    }
}

struct SettingsView: View {
    @ObservedObject var model: MonitorModel
    @Environment(\.dismiss) private var dismiss
    @AppStorage("backgroundSamplingEnabled") private var backgroundSampling = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("后台定时采样", isOn: $backgroundSampling)
                } header: {
                    Text("后台监测")
                } footer: {
                    Text("开启后，iOS 会在后台间歇唤醒 App 记录一次数据。系统不保证间隔（通常 15 分钟以上，低电量模式下可能暂停），数据会出现在“历史”里。")
                }

                Section("数据") {
                    Button(role: .destructive) {
                        model.clearHistory()
                    } label: {
                        Text("清空历史记录")
                    }
                }

                Section("说明") {
                    Text("GPU、温度、电池健康和各 App 的单独占用属于 iOS 未公开的能力，普通 App 无法读取。这里只展示系统公开接口能拿到的整机数据。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
            .onChange(of: backgroundSampling) { enabled in
                if enabled {
                    BackgroundSampler.scheduleIfNeeded()
                } else {
                    BackgroundSampler.cancelAll()
                }
            }
        }
    }
}

func formatBytes(_ value: Double) -> String {
    let units = ["B", "KB", "MB", "GB", "TB"]
    var number = max(value, 0)
    var index = 0
    while number >= 1024, index < units.count - 1 {
        number /= 1024
        index += 1
    }
    if index == 0 {
        return "\(Int(number)) B"
    }
    return String(format: "%.1f %@", number, units[index])
}

func formatRate(_ bytesPerSecond: Double) -> String {
    formatBytes(bytesPerSecond) + "/s"
}

func formatUptime(_ seconds: TimeInterval) -> String {
    let total = Int(seconds)
    let days = total / 86400
    let hours = (total % 86400) / 3600
    let minutes = (total % 3600) / 60
    if days > 0 {
        return "\(days) 天 \(hours) 小时"
    }
    if hours > 0 {
        return "\(hours) 小时 \(minutes) 分"
    }
    return "\(minutes) 分"
}
