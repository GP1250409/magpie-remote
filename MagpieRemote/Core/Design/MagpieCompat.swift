import SwiftUI

// MARK: - iOS 16 兼容层

extension Animation {
    /// iOS 17 `.magpieSnappy(duration:)` 的 iOS 16 等价实现。
    static func magpieSnappy(duration: Double = 0.3) -> Animation {
        .spring(response: duration, dampingFraction: 0.86, blendDuration: 0)
    }
}

extension View {
    /// iOS 17 `.magpieScrollClipDisabled()` 的 iOS 16 兼容包装（iOS 16 上不做处理）。
    @ViewBuilder
    func magpieScrollClipDisabled(_ disabled: Bool = true) -> some View {
        if #available(iOS 17.0, *) {
            self.scrollClipDisabled(disabled)
        } else {
            self
        }
    }
}


extension ContentTransition {
    /// iOS 17 `.numericText()` 的 iOS 16 兼容替代。
    static var magpieNumericText: ContentTransition {
        if #available(iOS 17.0, *) {
            return .numericText()
        } else {
            return .opacity
        }
    }
}
