import SwiftUI
import UIKit

@main
struct MonitorApp: App {
    init() {
        // 电池监测必须在读取 batteryLevel / batteryState 之前开启
        UIDevice.current.isBatteryMonitoringEnabled = true
        BackgroundSampler.register()
    }

    var body: some Scene {
        WindowGroup {
            DashboardView()
        }
    }
}
