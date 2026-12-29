import Foundation

/// 抖音网页端接口文档（仅说明，不保证长期有效）。
///
/// Awe / DouDuo / douyin-tv 这类第三方客户端都是走抖音 Web 端，
/// 因为抖音没有公开的推荐接口。抖音一改版，这些接口就可能失效，
/// 这是这类客户端天生的风险，代码里任何一处失败都会回落到示例视频。
///
/// 用到的接口（GET，参数见函数内）：
/// 1. 推荐流：https://www.douyin.com/aweme/v1/web/tab/feed/
///    需要 msToken、cookie（ttwid / sid_guard 等），未登录只能拿到很少内容。
/// 2. 搜索：https://www.douyin.com/aweme/v1/web/search/item/
///    参数 keyword / cursor / count，同样依赖 cookie。
/// 3. 评论：https://www.douyin.com/aweme/v1/web/comment/list/
///    参数 aweme_id / cursor / count。
/// 4. 用户作品：https://www.douyin.com/aweme/v1/web/aweme/post/
///    参数 sec_user_id / cursor / count。
///
/// 注意：不要把自己的 cookie / token 写进代码或发给别人。
/// 登录、点赞、发评论等写操作必须登录，见 LoginView 的说明。
enum DouyinWebAPI {
    static let baseURL = URL(string: "https://www.douyin.com")!

    /// 推荐流接口（未登录时大概率返回空或需要验证，调用方要处理失败）。
    static func feedURL(cursor: Int = 0, count: Int = 10) -> URL {
        var c = URLComponents(string: "https://www.douyin.com/aweme/v1/web/tab/feed/")!
        c.queryItems = [
            URLQueryItem(name: "device_platform", value: "webapp"),
            URLQueryItem(name: "aid", value: "6383"),
            URLQueryItem(name: "cursor", value: "\(cursor)"),
            URLQueryItem(name: "count", value: "\(count)"),
        ]
        return c.url!
    }

    /// 搜索接口。
    static func searchURL(keyword: String, cursor: Int = 0) -> URL {
        var c = URLComponents(string: "https://www.douyin.com/aweme/v1/web/search/item/")!
        c.queryItems = [
            URLQueryItem(name: "device_platform", value: "webapp"),
            URLQueryItem(name: "aid", value: "6383"),
            URLQueryItem(name: "keyword", value: keyword),
            URLQueryItem(name: "cursor", value: "\(cursor)"),
            URLQueryItem(name: "count", value: "10"),
        ]
        return c.url!
    }

    /// 评论列表接口。
    static func commentListURL(awemeID: String, cursor: Int = 0) -> URL {
        var c = URLComponents(string: "https://www.douyin.com/aweme/v1/web/comment/list/")!
        c.queryItems = [
            URLQueryItem(name: "device_platform", value: "webapp"),
            URLQueryItem(name: "aid", value: "6383"),
            URLQueryItem(name: "aweme_id", value: awemeID),
            URLQueryItem(name: "cursor", value: "\(cursor)"),
            URLQueryItem(name: "count", value: "20"),
        ]
        return c.url!
    }
}
