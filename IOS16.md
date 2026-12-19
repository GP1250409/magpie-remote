# Magpie Remote iOS 16.6 适配说明

本分支（`ios16`）把原版（要求 iOS 26.0+）回移到 **iOS 16.0+**，可运行于 iOS 16.6 设备（TrollStore / 越狱自签安装）。

## 主要改动

| 原实现（iOS 17+/26+） | iOS 16 适配方案 |
| --- | --- |
| `@Observable` / Observation 框架（20 个类） | 改为 `ObservableObject` + `@Published`（`import Combine`） |
| `@Environment(Type.self)` / `.environment(obj)` | `@EnvironmentObject` / `.environmentObject(obj)` |
| `@Bindable` | `@ObservedObject` |
| `@State var vm = ViewModel()` | `@StateObject` |
| SwiftData（`@Model Connection`、`@Query`、`ModelContainer`） | `Connection` 改为 `Codable` 类；新增 `ConnectionStore`（JSON 文件存于 Application Support/MagpieRemote/connections.json） |
| iOS 18 `Tab` / `TabSection` / `.sidebarAdaptable` + iOS 26 原生 `UITabBarController` 壳 | 删除 `MagpieCompactShellController.swift`、`LiquidTabOverflowMenu.swift`；`MainTabView` 改用经典 `TabView` + `.tabItem`（固定标签 + 「更多」页） |
| `.navigationTransition(.zoom)` / `.matchedTransitionSource` | 移除（iOS 16 无对应 API） |
| `ContentUnavailableView` | 新增 `MagpieEmptyState` 兼容视图 |
| `SectorMark`（iOS 17 Charts） | 改用 `Circle().trim(...).stroke(...)` 自绘环形图 |
| `.snappy(duration:)` / `.numericText()` / `.scrollClipDisabled()` | `MagpieCompat.swift` 中的 iOS 16 兼容包装 |
| `.topBarLeading` / `.topBarTrailing` | `.navigationBarLeading` / `.navigationBarTrailing` |
| `.onChange(of:) { old, new in }` | iOS 16 单参数闭包 `.onChange(of:) { new in }` |
| `keyframeAnimator`（About 页 Logo 脉冲） | `scaleEffect` + `withAnimation` |
| `glassEffect` / `GlassEffectContainer` | 原本已有 `#available(iOS 26.0, *)` 回退（material / 系统卡片底色） |

## 构建

`.github/workflows/ios16-build.yml`：`macos-26` runner + Xcode 26，`xcodegen generate` 后 `xcodebuild archive`（无签名），产出 `MagpieRemote-ios16.ipa` artifact。

本地产物需 `ldid -S -Cadhoc` 自签后供 TrollStore 安装。
