import SwiftUI

/// 液态玻璃（Liquid Glass，iOS 26+），对标 Awe 的玻璃效果。
///
/// 做法：
/// - iOS 26+：用 SwiftUI 原生 `.glassEffect(.regular, in: 形状)`，
///   这就是 iOS 26 的液态玻璃材质：玻璃会折射、放大背后的视频内容，
///   边缘有清晰的高光，按钮按下去有玻璃的缩放反馈（.interactive()）。
/// - iOS 26 以下：回退到 `.ultraThinMaterial`，效果是普通半透明毛玻璃，
///   只是没有液态玻璃的折射和高光。
/// - 颜色：用 `.tint(.white.opacity(0.15))` 轻轻提亮，不盖住视频。
///
/// 用到的地方（见各 View）：
/// - 视频页顶部切换栏：推荐 / 关注 / 同城 / 直播 → 玻璃胶囊
/// - 右侧操作栏：点赞 / 评论 / 收藏 / 分享 → 玻璃圆形按钮
/// - 底部作者信息区 → 玻璃胶囊条
/// - 评论弹窗、搜索框 → 玻璃圆角矩形
/// - 听抖音的播放控制条 → 玻璃胶囊
@available(iOS 26, *)
private struct LiquidGlassCapsule: ViewModifier {
    func body(content: Content) -> some View {
        content.glassEffect(.regular.tint(.white.opacity(0.12)).interactive(), in: .capsule)
    }
}

@available(iOS 26, *)
private struct LiquidGlassCircle: ViewModifier {
    func body(content: Content) -> some View {
        content.glassEffect(.regular.tint(.white.opacity(0.12)).interactive(), in: .circle)
    }
}

@available(iOS 26, *)
private struct LiquidGlassRounded: ViewModifier {
    var radius: CGFloat
    func body(content: Content) -> some View {
        content.glassEffect(.regular.tint(.white.opacity(0.12)).interactive(), in: .rect(cornerRadius: radius))
    }
}

extension View {
    /// 玻璃胶囊（顶部切换栏、底部作者区、听抖音控制条用）。
    func glassCapsule() -> some View {
        if #available(iOS 26, *) {
            return AnyView(modifier(LiquidGlassCapsule()))
        } else {
            return AnyView(background(.ultraThinMaterial, in: Capsule()))
        }
    }

    /// 玻璃圆形按钮（右侧点赞 / 评论 / 收藏 / 分享用）。
    func glassCircle() -> some View {
        if #available(iOS 26, *) {
            return AnyView(modifier(LiquidGlassCircle()))
        } else {
            return AnyView(background(.ultraThinMaterial, in: Circle()))
        }
    }

    /// 玻璃圆角矩形（评论弹窗、搜索框用）。
    func glassRounded(radius: CGFloat = 20) -> some View {
        if #available(iOS 26, *) {
            return AnyView(modifier(LiquidGlassRounded(radius: radius)))
        } else {
            return AnyView(background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: radius)))
        }
    }
}
