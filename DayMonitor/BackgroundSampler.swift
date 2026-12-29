import BackgroundTasks
import Foundation
import UIKit

/// 后台定时采样。iOS 只允许“系统调度”的间歇执行，无法持续后台运行。
enum BackgroundSampler {
    static let refreshIdentifier = "com.daytodo.monitor.refresh"
    static let processingIdentifier = "com.daytodo.monitor.processing"
    static let enabledKey = "backgroundSamplingEnabled"

    static func register() {
        _ = BGTaskScheduler.shared.register(
            forTaskWithIdentifier: refreshIdentifier,
            using: nil
        ) { task in
            handle(task)
        }
        _ = BGTaskScheduler.shared.register(
            forTaskWithIdentifier: processingIdentifier,
            using: nil
        ) { task in
            handle(task)
        }
    }

    static var isEnabled: Bool {
        UserDefaults.standard.bool(forKey: enabledKey)
    }

    /// 向系统申请下一次后台唤醒（系统只保证“会尽量调度”，不保证时间）。
    static func scheduleIfNeeded() {
        guard isEnabled else { return }

        let refresh = BGAppRefreshTaskRequest(identifier: refreshIdentifier)
        refresh.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)
        try? BGTaskScheduler.shared.submit(refresh)

        let processing = BGProcessingTaskRequest(identifier: processingIdentifier)
        processing.earliestBeginDate = Date(timeIntervalSinceNow: 30 * 60)
        processing.requiresNetworkConnectivity = false
        processing.requiresExternalPower = false
        try? BGTaskScheduler.shared.submit(processing)
    }

    static func cancelAll() {
        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: refreshIdentifier)
        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: processingIdentifier)
    }

    private static func handle(_ task: BGTask) {
        // 先把下一次唤醒排上，保证周期延续
        scheduleIfNeeded()

        let gate = CompletionGate()
        task.expirationHandler = {
            gate.finish(task, success: false)
        }

        DispatchQueue.global(qos: .utility).async {
            // 让 CPU / 网络统计形成一次采样间隔
            Thread.sleep(forTimeInterval: 0.4)
            if gate.isFinished { return }

            let collector = MetricsCollector()
            if let snapshot = collector.sample() {
                HistoryStore.append(HistoryPoint(snapshot: snapshot))
                gate.finish(task, success: true)
            } else {
                gate.finish(task, success: false)
            }
        }
    }
}

/// 保证 BGTask 的 setTaskCompleted 只被调用一次（过期回调与正常完成可能竞争）。
final class CompletionGate {
    private let lock = NSLock()
    private var finished = false

    var isFinished: Bool {
        lock.lock()
        defer { lock.unlock() }
        return finished
    }

    func finish(_ task: BGTask, success: Bool) {
        lock.lock()
        if finished {
            lock.unlock()
            return
        }
        finished = true
        lock.unlock()
        task.setTaskCompleted(success: success)
    }
}
