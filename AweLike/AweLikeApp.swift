import SwiftUI

/// AweLike 入口。iOS 26+，SwiftUI。
/// 结构：ContentView（底部 Tab）→ Feed / Search / Live / Listen / Profile。
@main
struct AweLikeApp: App {
    @StateObject private var feedService = FeedService()
    @StateObject private var listenService = ListenService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(feedService)
                .environmentObject(listenService)
                .preferredColorScheme(.dark)
        }
    }
}
