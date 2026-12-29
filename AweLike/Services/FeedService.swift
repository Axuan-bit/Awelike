import Foundation

/// 视频流数据层：先试抖音网页端，失败回落到内置示例视频。
/// 示例视频用 Google 公开的示例视频桶（Big Buck Bunny 等），
/// 只是为了让 App 不登录也能跑起来、能看倍速 / 弹幕 / 画中画，
/// 不是抖音的真实内容。接通真实接口后把 sampleVideos 换成解析结果即可。
@MainActor
final class FeedService: ObservableObject {
    enum Tab: String, CaseIterable { case recommend = "推荐", following = "关注", city = "同城", live = "直播" }

    @Published var videos: [Video] = []
    @Published var isLoading = false
    @Published var usingSampleData = true   // true = 正在用示例视频
    @Published var searchResults: [Video] = []

    /// 内置示例视频（公开示例源）。
    static let sampleVideos: [Video] = [
        Video(id: "bbb", title: "Big Buck Bunny（示例视频）", author: "Blender Foundation",
              authorAvatar: "", videoURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4")!,
              coverURL: nil, likeCount: 3120, commentCount: 2698, shareCount: 73, kind: .video, city: "武汉", isLive: false),
        Video(id: "sintel", title: "Sintel（示例视频）", author: "Blender Foundation",
              authorAvatar: "", videoURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/Sintel.mp4")!,
              coverURL: nil, likeCount: 1890, commentCount: 412, shareCount: 21, kind: .video, city: "北京", isLive: false),
        Video(id: "tears", title: "Tears of Steel（示例视频）", author: "Blender Foundation",
              authorAvatar: "", videoURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/TearsOfSteel.mp4")!,
              coverURL: nil, likeCount: 2450, commentCount: 530, shareCount: 44, kind: .video, city: "上海", isLive: false),
        Video(id: "elephants", title: "Elephants Dream（示例视频）", author: "Blender Foundation",
              authorAvatar: "", videoURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4")!,
              coverURL: nil, likeCount: 980, commentCount: 120, shareCount: 9, kind: .video, city: "武汉", isLive: false),
    ]

    func load(tab: Tab) async {
        isLoading = true
        defer { isLoading = false }
        // 1) 尝试抖音网页端推荐流。未登录通常拿不到数据，直接走回落。
        if let real = await fetchRealFeed() {
            videos = real
            usingSampleData = false
            return
        }
        // 2) 回落：示例视频。关注页只显示前两条，同城按 city 过滤。
        switch tab {
        case .recommend: videos = Self.sampleVideos
        case .following: videos = Array(Self.sampleVideos.prefix(2))
        case .city: videos = Self.sampleVideos.filter { $0.city == "武汉" }
        case .live: videos = []   // 直播是占位列表，见 LiveView
        }
        usingSampleData = true
    }

    /// 尝试请求真实推荐流。现在只做一次探测请求，解析留给以后加功能时补。
    /// 返回 nil 表示不可用，调用方回落到示例视频。
    private func fetchRealFeed() async -> [Video]? {
        var req = URLRequest(url: DouyinWebAPI.feedURL())
        req.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 26_0 like Mac OS X) AppleWebKit/605.1.15", forHTTPHeaderField: "User-Agent")
        req.setValue("https://www.douyin.com/", forHTTPHeaderField: "Referer")
        do {
            let (data, response) = try await URLSession.shared.data(for: req)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200,
                  !data.isEmpty,
                  // 抖音未登录时常返回验证页，里面没有 aweme_list，直接判为不可用
                  String(data: data, encoding: .utf8)?.contains("aweme_list") == true
            else { return nil }
            // TODO: 解析 aweme_list → [Video]。这是以后加功能的第一步，
            // 解析字段：aweme_id / desc / author.nickname / video.play_addr.url_list / statistics。
            return nil
        } catch {
            return nil
        }
    }

    /// 搜索：先在示例视频里按标题过滤；真实搜索接口同上，需要登录 cookie。
    func search(keyword: String) {
        let q = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { searchResults = []; return }
        searchResults = Self.sampleVideos.filter { $0.title.localizedCaseInsensitiveContains(q) || $0.author.localizedCaseInsensitiveContains(q) }
    }
}
