import SwiftUI

/// 底部 Tab：首页（视频流）/ 搜索 / 直播 / 听抖音 / 我的。
struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            FeedView().tabItem { Label("首页", systemImage: "play.house") }.tag(0)
            SearchView().tabItem { Label("搜索", systemImage: "magnifyingglass") }.tag(1)
            LiveView().tabItem { Label("直播", systemImage: "dot.radiowaves.left.and.right") }.tag(2)
            ListenView().tabItem { Label("听抖音", systemImage: "headphones") }.tag(3)
            ProfileView().tabItem { Label("我的", systemImage: "person") }.tag(4)
        }
        .tint(.white)
    }
}
