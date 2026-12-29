import SwiftUI

/// 评论弹窗：玻璃圆角矩形底。
/// 现在是本地示例评论；真实评论需要登录抖音，见 LoginView。
/// 登录后把 loadComments() 换成 DouyinWebAPI.commentListURL 的解析即可。
struct CommentsSheet: View {
    let video: Video
    @Environment(\.dismiss) var dismiss
    @State private var comments: [CommentItem] = [
        CommentItem(author: "路人甲", text: "这视频拍得真好", likeCount: 128),
        CommentItem(author: "彭", text: "液态玻璃确实好看", likeCount: 45,
                    replies: [CommentItem(author: "路人甲", text: "同意", likeCount: 3)]),
    ]
    @State private var draft = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("评论 · \(video.commentCount)").font(.headline).foregroundStyle(.white)
                Spacer()
                Button { dismiss() } label: { Image(systemName: "xmark").foregroundStyle(.white) }
                    .frame(width: 32, height: 32).glassCircle()
            }
            .padding()

            List {
                ForEach($comments) { $comment in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(comment.author).font(.subheadline.bold()).foregroundStyle(.white)
                        Text(comment.text).foregroundStyle(.white.opacity(0.9))
                        HStack(spacing: 16) {
                            Button { comment.isLiked.toggle(); comment.likeCount += comment.isLiked ? 1 : -1 } label: {
                                Label("\(comment.likeCount)", systemImage: comment.isLiked ? "heart.fill" : "heart")
                            }
                            Button("回复") { /* 回复输入以后加，结构已留好 */ }
                        }
                        .font(.caption).foregroundStyle(.white.opacity(0.7))
                        ForEach(comment.replies) { reply in
                            Text("\(reply.author)：\(reply.text)").font(.caption).foregroundStyle(.white.opacity(0.8)).padding(.leading, 12)
                        }
                    }
                    .listRowBackground(Color.clear)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)

            // 评论输入框：玻璃圆角。
            HStack {
                TextField("写评论…（未登录仅本地显示）", text: $draft)
                    .textFieldStyle(.plain).foregroundStyle(.white)
                    .onSubmit { send() }
                Button("发送", action: send).font(.subheadline.bold()).foregroundStyle(.white)
            }
            .padding(10)
            .glassRounded(radius: 16)
            .padding()
        }
        .background(Color.black.opacity(0.92))
    }

    private func send() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        comments.insert(CommentItem(author: "我", text: text, likeCount: 0), at: 0)
        draft = ""
    }
}
