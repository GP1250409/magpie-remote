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

## v0.5.0 同步（2026-12-20）

基于上游 `v0.4.0` → `v0.5.0`（magpie `v0.1.6760` + `#8` 用量百分比修复）合并：

- 4 个 ViewModel 冲突按 `ObservableObject` + `@Published` 解决（新增 `usageHidden`、`searchOnlyTyped`、`pageSize`、`spendCaps`、`viaAll`）。
- 新增 4 个上游 sheet 按本分支兼容方式改写：`@Environment(AppModel.self)` → `@EnvironmentObject`、`@Bindable` → `@ObservedObject`、`ContentUnavailableView` → `MagpieEmptyState`、双参数 `onChange` → 单参数。
- `project.yml` 保持 `SWIFT_VERSION 5.0`、版本号随上游升至 `0.5.0`。
- 修复原生端「显示剩余额度」（`quotaLeft`）只在标线上生效、百分比与进度条仍显示已用的问题：Usage 配额卡片与 Agents 配额面板在开启时改为显示并填充剩余量。
- 修复一批设置开关不生效：当前 magpie（v0.1.6925）`POST /api/settings` 不会修改独立路由设置的字段，原生端改为调用对应端点：`textSize` → `/api/settings/text-size`、`quotaLeft` → `/api/settings/quota-left`、`lan` → `/api/settings/lan`、`codexAgentsV1` → `/api/settings/codex-agents-v1`、`gatewayConversations` → `/api/sessions/recording`（随后重读设置）、`redactModel` → `/api/privacy-model`（随后重读设置）。
- Agents 配额面板与 Usage 配额卡片改为展示全部配额窗口，并按 Web 控制台规则合并共享额度池（Antigravity 显示 Gemini / Claude & GPT 的 5 小时与 7 天窗口）；`gatewayConversations` 省略字段按 false 解析，避免关掉后仍显示开启。

## 构建

`.github/workflows/ios16-build.yml`：`macos-26` runner + Xcode 26，`xcodegen generate` 后 `xcodebuild archive`（无签名），产出 `MagpieRemote-ios16.ipa` artifact。

本地产物需 `ldid -S -Cadhoc` 自签后供 TrollStore 安装。
