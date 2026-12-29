import SwiftUI

/// 搜索页：玻璃搜索框 + 结果列表。点一条进视频流（这里先播该条）。
struct SearchView: View {
    @EnvironmentObject var feed: FeedService
    @State private var keyword = ""
    @State private var selected: Video?

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "magnifyingglass").foregroundStyle(.white.opacity(0.7))
                TextField("搜索视频、作者", text: $keyword)
                    .textFieldStyle(.plain).foregroundStyle(.white)
                    .onSubmit { feed.search(keyword: keyword) }
                    .submitLabel(.search)
                if !keyword.isEmpty {
                    Button { keyword = ""; feed.searchResults = [] } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.white.opacity(0.7))
                    }
                }
            }
            .padding(12)
            .glassRounded(radius: 18)

            if feed.searchResults.isEmpty {
                Text(keyword.isEmpty ? "输入关键词搜索" : "没有找到相关视频（示例数据）")
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.top, 40)
                Spacer()
            } else {
                List(feed.searchResults) { video in
                    Button { selected = video } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(video.title).foregroundStyle(.white)
                            Text("@\(video.author) · \(video.likeCount) 赞").font(.caption).foregroundStyle(.white.opacity(0.6))
                        }
                    }
                    .listRowBackground(Color.clear)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .padding()
        .background(Color.black)
        .sheet(item: $selected) { video in VideoCell(video: video) }
    }
}
