# DayMonitor（设备监测）— iOS 性能监控工程

一个用 SwiftUI 写的 iPhone 整机资源监控 App：简单卡片仪表盘 + 历史曲线 + 系统调度的后台采样。工程可在 GitHub Actions 云端 macOS 上自动编译成未签名 IPA，再用 Sideloadly 重签安装。

## 能显示什么

| 指标 | 来源 | 说明 |
| --- | --- | --- |
| CPU 占用 | `host_processor_info` 差值 | 整机实时，所有核心合计 |
| 内存 | `host_statistics64` | 已用 = active + wired + compressed；另显示本 App 的 `phys_footprint` |
| 电池 | `UIDevice` | 百分比、充电状态 |
| 存储 | 卷容量 API | 已用 / 总量 / 可用 |
| 网络速率 | `getifaddrs` + `if_data` | 所有物理网卡（Wi‑Fi 与蜂窝）上下行合计，按 1 秒差值算速率 |
| 热状态 | `ProcessInfo.thermalState` | 正常 / 偏热 / 过热 / 严重过热（不是温度数值） |
| 设备信息 | `uname` + `UIDevice` | 型号、系统版本、运行时长 |
| 历史曲线 | 本地 JSON | 前台每 60 秒记一条，最多 720 条 |

### 做不到的部分（iOS 限制，不是 bug）

- GPU 占用、真实温度、电池健康/循环次数、充电功率
- 其他 App 各自的 CPU / 内存 / 流量
- 真正的“持续后台运行”：iOS 只允许系统调度的间歇唤醒

## 后台监测说明

在 App 的“设置”里打开“后台定时采样”后，会向系统申请两种后台任务：

- `BGAppRefreshTask`（标识符 `com.daytodo.monitor.refresh`）
- `BGProcessingTask`（标识符 `com.daytodo.monitor.processing`）

每次被系统唤醒时采样一次并写入历史 JSON。**调度时间由 iOS 决定**（通常 15 分钟以上，低电量模式下可能暂停），不会持续刷新。App 进入后台时会自动重新申请下一次任务；用免费 Apple ID 重签的 App 过期后，后台任务也随之停止。

页面上的实时数字只在 App 打开时每秒刷新。

## 目录结构

```
DayMonitor/
├─ DayMonitor.xcodeproj/            Xcode 工程 + 共享 scheme
├─ DayMonitor/
│  ├─ MonitorApp.swift              入口（注册后台任务、开启电池监测）
│  ├─ Metrics.swift                 系统指标采集、快照模型、历史持久化
│  ├─ BackgroundSampler.swift       后台任务调度与采样
│  ├─ MonitorModel.swift            前台 1 秒采样 + 60 秒入库
│  ├─ DashboardView.swift           仪表盘、卡片、历史曲线、设置页
│  ├─ Info.plist                    后台模式与任务标识符
│  └─ Assets.xcassets/              图标与强调色
├─ scripts/
│  ├─ gen_xcode_project.py          重新生成 pbxproj / scheme
│  ├─ make_icon.py                  重新生成 1024 图标
│  └─ verify_project.py             静态自检
├─ .github/workflows/build-ipa.yml  云端 macOS 编译未签名 IPA
└─ README.md
```

## 构建与安装

与 DayTodo 相同的流程：

1. 把本目录作为仓库根推送到 GitHub（建议 Public，公开仓库的标准 macOS runner 免费）。
2. Actions 里等 `Build unsigned IPA` 完成，下载产物 `DayMonitor-unsigned-ipa-*`，解压出 `DayMonitor-unsigned.ipa`。
3. Windows 上用 Sideloadly（已安装；需要 iTunes + Apple Mobile Device Support）：拖入 IPA → 填 Apple ID → Start。
4. 手机上信任开发者证书后打开“设备监测”。

工作流里用的是 4 个免费标准 macOS runner 的矩阵（`macos-26`、`macos-15`、`macos-26-intel`、`macos-15-intel`）。GitHub 的 macOS arm64 池经常排队超过 15 分钟被自动取消，多池同时排队能显著提高成功率。

## 本地自检

```powershell
python scripts/gen_xcode_project.py   # 改工程结构后重新生成
python scripts/make_icon.py           # 重新生成图标
python scripts/verify_project.py      # 静态检查
```
