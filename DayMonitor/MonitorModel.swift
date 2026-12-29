import Combine
import Foundation
import UIKit

/// 前台每秒采样一次，每 60 秒写一条历史记录。
final class MonitorModel: ObservableObject {
    @Published var snapshot = MetricSnapshot.empty
    @Published var history: [HistoryPoint] = []
    @Published var showingSettings = false

    private let collector = MetricsCollector()
    private var timer: Timer?
    private var lastRecorded = Date.distantPast
    private let recordInterval: TimeInterval = 60
    private let maxHistoryCount = 720
    private let historyQueue = DispatchQueue(label: "com.daytodo.monitor.history", qos: .utility)

    init() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        history = HistoryStore.load()
        _ = collector.sample()
        startTimer()
    }

    deinit {
        timer?.invalidate()
    }

    private func startTimer() {
        let newTimer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(newTimer, forMode: .common)
        timer = newTimer
    }

    func tick() {
        guard let next = collector.sample() else { return }
        snapshot = next

        let now = Date()
        guard now.timeIntervalSince(lastRecorded) >= recordInterval else { return }
        lastRecorded = now

        let point = HistoryPoint(snapshot: next, date: now)
        history.append(point)
        if history.count > maxHistoryCount {
            history.removeFirst(history.count - maxHistoryCount)
        }
        let toSave = history
        historyQueue.async {
            HistoryStore.save(toSave)
        }
    }

    func clearHistory() {
        history.removeAll()
        historyQueue.async {
            HistoryStore.save([])
        }
    }
}
