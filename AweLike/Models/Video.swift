import Foundation

/// 一条视频（图文 / 直播在 Feed 里用同一模型，kind 区分）。
struct Video: Identifiable, Hashable {
    enum Kind: String { case video, image, live }

    let id: String
    let title: String
    let author: String
    let authorAvatar: String   // 远程图片 URL，可为空
    let videoURL: URL
    let coverURL: URL?
    let likeCount: Int
    let commentCount: Int
    let shareCount: Int
    let kind: Kind
    let city: String?          // 同城用
    let isLive: Bool

    /// 本地点赞 / 收藏状态，不入库，重启即丢。
    var isLiked = false
    var isCollected = false
}

/// 一条弹幕：只在本地滚动显示，不发服务器。
struct DanmakuItem: Identifiable, Hashable {
    let id = UUID()
    let text: String
    let row: Int               // 0...2，轨道
    let speed: Double          // 秒走完一屏，越小越快
}

/// 一条评论：本地状态；真抖音评论需要登录，见 CommentsSheet。
struct CommentItem: Identifiable, Hashable {
    let id = UUID()
    let author: String
    let text: String
    var likeCount: Int
    var isLiked = false
    var replies: [CommentItem] = []
}
