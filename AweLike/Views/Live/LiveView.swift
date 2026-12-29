import SwiftUI

/// 直播页：占位列表，没有接真实直播流。
/// 真实直播要走抖音网页端直播接口，结构和 FeedService 一样，
/// 以后加功能时在这里把 placeholderLives 换成接口解析结果。
struct LiveView: View {
    struct LiveRoom: Identifiable { let id = UUID(); let title: String; let host: String; let viewers: Int }
    private let placeholderLives = [
        LiveRoom(title: "唱歌直播（示例）", host: "主播 A", viewers: 1204),
        LiveRoom(title: "聊天直播（示例）", host: "主播 B", viewers: 856),
        LiveRoom(title: "游戏直播（示例）", host: "主播 C", viewers: 3421),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("直播").font(.largeTitle.bold()).foregroundStyle(.white).padding(.top, 54)
            Text("占位列表 · 真实直播流待接入抖音网页端直播接口")
                .font(.caption).foregroundStyle(.white.opacity(0.6))
            List(placeholderLives) { room in
                HStack {
                    Circle().fill(Color.red).frame(width: 44, height: 44)
                        .overlay(Text("直播").font(.caption2.bold()).foregroundStyle(.white))
                    VStack(alignment: .leading) {
                        Text(room.title).foregroundStyle(.white)
                        Text("\(room.host) · \(room.viewers) 人在看").font(.caption).foregroundStyle(.white.opacity(0.6))
                    }
                    Spacer()
                    Text("进入").font(.caption.bold()).foregroundStyle(.white)
                        .padding(.horizontal, 10).padding(.vertical, 6).glassCapsule()
                }
                .listRowBackground(Color.clear)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
        .padding(.horizontal)
        .background(Color.black)
    }
}
