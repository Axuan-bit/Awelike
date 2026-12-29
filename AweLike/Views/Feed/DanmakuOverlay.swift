import SwiftUI

/// 弹幕层：每条弹幕从右往左飘过，轨道 0...2。
/// 纯本地显示，不发服务器；发弹幕见 VideoCell.sendDanmaku()。
struct DanmakuOverlay: View {
    let items: [DanmakuItem]

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                ForEach(items) { item in
                    Text(item.text)
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .shadow(color: .black, radius: 2)
                        .offset(x: geo.size.width, y: CGFloat(90 + item.row * 34))
                        .modifier(DanmakuDrift(duration: item.speed, width: geo.size.width))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

/// 从右向左匀速漂移，播完停在左外。
private struct DanmakuDrift: ViewModifier {
    let duration: Double
    let width: CGFloat
    @State private var x: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .offset(x: x)
            .onAppear {
                x = 0
                withAnimation(.linear(duration: duration)) { x = -(width + 300) }
            }
    }
}
