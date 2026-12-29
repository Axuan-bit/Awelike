import SwiftUI

/// 首页视频流：顶部是推荐 / 关注 / 同城 / 直播切换栏（液态玻璃胶囊），
/// 下面是竖屏上下滑的视频页。直播 Tab 在这里只切到占位列表，见 LiveView。
struct FeedView: View {
    @EnvironmentObject var feed: FeedService
    @State private var tab: FeedService.Tab = .recommend

    var body: some View {
        ZStack(alignment: .top) {
            if tab == .live {
                LiveView()
            } else if feed.videos.isEmpty {
                ProgressView("加载中…").tint(.white)
            } else {
                // 竖屏分页滑动：TabView + PageTabViewStyle。
                TabView {
                    ForEach(feed.videos) { video in
                        VideoCell(video: video)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .ignoresSafeArea()
            }

            // 顶部切换栏：液态玻璃胶囊，视频内容透过玻璃能看到。
            HStack(spacing: 4) {
                ForEach(FeedService.Tab.allCases, id: \.self) { item in
                    Button(item.rawValue) { tab = item }
                        .font(.system(size: 16, weight: tab == item ? .bold : .regular))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(tab == item ? Color.white.opacity(0.25) : Color.clear, in: Capsule())
                }
            }
            .padding(4)
            .glassCapsule()
            .padding(.top, 54)
        }
        .background(Color.black)
        .task(id: tab) { await feed.load(tab: tab) }
        // 示例数据提示：不登录时显示，告诉用户现在是示例视频。
        .overlay(alignment: .bottom) {
            if feed.usingSampleData {
                Text("示例视频 · 登录后可看真实推荐流")
                    .font(.caption).foregroundStyle(.white.opacity(0.7))
                    .padding(.bottom, 90)
            }
        }
    }
}
