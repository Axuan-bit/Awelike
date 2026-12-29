import SwiftUI

/// 登录占位页：现在不做真登录，只讲清楚规则。
///
/// 为什么是占位：
/// - 真抖音登录要走抖音网页端的扫码 / 短信登录，拿到 cookie（ttwid、sid_guard、msToken）才能
///   点赞、评论、看关注。没有官方接口，这一步必须用户自己在 WebView 里扫码完成。
/// - 第三方客户端有封号风险：抖音可能限流、封控账号。Awe 的 README 里也是这么写的。
///   用小号、别在第三方客户端里做营销、频繁操作，是能降低风险的做法，但不能保证不封。
/// 以后加功能：在这里加一个 WKWebView 打开 https://www.douyin.com/login，
/// 登录成功后把 cookie 存进钥匙串（Keychain），FeedService 再带着 cookie 去请求。
struct LoginView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("登录抖音").font(.largeTitle.bold()).foregroundStyle(.white)
            Text("登录后才能：点赞、评论、收藏、看关注、私信。")
                .foregroundStyle(.white.opacity(0.85))
            VStack(alignment: .leading, spacing: 8) {
                Text("⚠️ 先说风险").font(.headline).foregroundStyle(.white)
                Text("这是第三方客户端，不是抖音官方 App。抖音改版可能导致功能失效，也可能封控账号。请自行承担风险，建议用小号。")
                    .foregroundStyle(.white.opacity(0.8))
            }
            .padding().glassRounded(radius: 18)
            Text("登录方式（待实现）：在应用内打开抖音网页扫码登录，cookie 只存在本机钥匙串，不上传服务器。")
                .font(.caption).foregroundStyle(.white.opacity(0.7))
            Spacer()
            Button("我知道了") { dismiss() }
                .font(.headline).foregroundStyle(.black)
                .frame(maxWidth: .infinity).padding(.vertical, 12)
                .background(.white, in: Capsule())
        }
        .padding()
        .background(Color.black)
    }
}

/// 我的页：登录入口 + 设置占位。
struct ProfileView: View {
    @State private var showLogin = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("我的").font(.largeTitle.bold()).foregroundStyle(.white).padding(.top, 54)
            Button("登录抖音") { showLogin = true }
                .font(.headline).foregroundStyle(.black)
                .padding(.horizontal, 24).padding(.vertical, 12)
                .background(.white, in: Capsule())
            Text("版本 0.1.0 · 未登录时只能看示例视频").font(.caption).foregroundStyle(.white.opacity(0.6))
            Spacer()
        }
        .padding()
        .background(Color.black)
        .sheet(isPresented: $showLogin) { LoginView() }
    }
}
