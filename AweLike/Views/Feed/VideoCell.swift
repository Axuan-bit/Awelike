import AVKit
import SwiftUI

/// 一个视频页：播放器 + 弹幕 + 右侧玻璃操作栏 + 底部玻璃作者区 + 进度条。
/// 手势：双击点赞；长按加速（松手恢复）；单击暂停 / 播放。
struct VideoCell: View {
    let video: Video
    @EnvironmentObject var listen: ListenService
    @State private var player: AVPlayer?
    @State private var isPlaying = false
    @State private var liked = false
    @State private var showComments = false
    @State private var showSpeedMenu = false
    @State private var speed: Float = 1
    @State private var progress: Double = 0
    @State private var danmaku: [DanmakuItem] = []
    @State private var danmakuText = ""
    @State private var pipController: AVPictureInPictureController?
    @State private var showLikeBurst = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VideoPlayer(player: player ?? AVPlayer())
                .ignoresSafeArea()
                .onTapGesture(count: 2) { like() }
                .onTapGesture(count: 1) { togglePlay() }
                // 长按加速：按住 2 倍速，松手回原来的倍速。
                .onLongPressGesture(minimumDuration: 0.3, pressing: { pressing in
                    player?.rate = pressing ? 2 : speed
                }, perform: {})

            // 弹幕层。
            DanmakuOverlay(items: danmaku)

            // 双击点赞的大红心。
            if showLikeBurst {
                Image(systemName: "heart.fill").font(.system(size: 90))
                    .foregroundStyle(.red).opacity(0.9)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            // 右侧操作栏：玻璃圆形按钮。
            VStack(spacing: 18) {
                GlassIconButton(systemName: liked ? "heart.fill" : "heart", count: video.likeCount + (liked ? 1 : 0), tint: liked ? .red : .white) { like() }
                GlassIconButton(systemName: "message", count: video.commentCount) { showComments = true }
                GlassIconButton(systemName: "star", count: video.shareCount) { /* 收藏：本地状态，见 Video.isCollected */ }
                GlassIconButton(systemName: "square.and.arrow.up", count: nil) { /* 分享：系统分享面板以后加 */ }
                // 倍速按钮。
                Button(speedLabel) {
                    showSpeedMenu = true
                }
                .font(.caption.bold()).foregroundStyle(.white)
                .frame(width: 48, height: 48).glassCircle()
                // 画中画。
                Button { startPiP() } label: {
                    Image(systemName: "pip").font(.title3).foregroundStyle(.white)
                }
                .frame(width: 48, height: 48).glassCircle()
                // 听抖音：把这条加进听歌单。
                Button { listen.startListening(videos: [video]) } label: {
                    Image(systemName: "headphones").font(.title3).foregroundStyle(.white)
                }
                .frame(width: 48, height: 48).glassCircle()
            }
            .padding(.trailing, 12)
            .padding(.bottom, 130)

            // 底部作者信息区：液态玻璃胶囊条。
            VStack(alignment: .leading, spacing: 6) {
                Text("@\(video.author)").font(.headline).foregroundStyle(.white)
                Text(video.title).font(.subheadline).foregroundStyle(.white.opacity(0.9)).lineLimit(2)
                // 发弹幕输入框（本地显示）。
                HStack {
                    TextField("发个弹幕…", text: $danmakuText)
                        .textFieldStyle(.plain).foregroundStyle(.white)
                        .onSubmit { sendDanmaku() }
                    Button("发送", action: sendDanmaku)
                        .font(.caption.bold()).foregroundStyle(.white)
                }
            }
            .padding(12)
            .glassRounded(radius: 18)
            .padding(.horizontal, 12)
            .padding(.bottom, 100)
            .frame(maxWidth: .infinity, alignment: .leading)

            // 进度条。
            ProgressView(value: progress)
                .tint(.white)
                .padding(.horizontal, 0)
                .frame(height: 2)
                .padding(.bottom, 82)
        }
        .onAppear { setupPlayer() }
        .onDisappear { player?.pause(); isPlaying = false }
        .sheet(isPresented: $showComments) { CommentsSheet(video: video) }
        .confirmationDialog("倍速", isPresented: $showSpeedMenu) {
            ForEach([0.5, 1.0, 1.5, 2.0] as [Float], id: \.self) { value in
                Button("\(value, specifier: "%.1f")x") { speed = value; player?.rate = value }
            }
        }
    }

    private var speedLabel: String {
        speed == 1 ? "倍速" : String(format: "%.1fx", speed)
    }

    private func setupPlayer() {
        let item = AVPlayerItem(url: video.videoURL)
        let p = AVPlayer(playerItem: item)
        p.actionAtItemEnd = .none
        NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: item, queue: .main) { _ in
            p.seek(to: .zero); p.play()
        }
        // 进度监听。
        p.addPeriodicTimeObserver(forInterval: CMTime(seconds: 0.5, preferredTimescale: 600), queue: .main) { time in
            if let d = p.currentItem?.duration.seconds, d > 0 { progress = time.seconds / d }
        }
        player = p
        p.rate = speed
        p.play()
        isPlaying = true
        // 初始弹幕（示例）。
        danmaku = [
            DanmakuItem(text: "太好看了", row: 0, speed: 8),
            DanmakuItem(text: "前排", row: 1, speed: 10),
            DanmakuItem(text: "这就是液态玻璃？", row: 2, speed: 9),
        ]
    }

    private func togglePlay() {
        guard let player else { return }
        if isPlaying { player.pause() } else { player.play() }
        isPlaying.toggle()
    }

    private func like() {
        liked.toggle()
        showLikeBurst = true
        Task { try? await Task.sleep(for: .milliseconds(600)); showLikeBurst = false }
    }

    private func sendDanmaku() {
        let text = danmakuText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        danmaku.append(DanmakuItem(text: text, row: Int.random(in: 0...2), speed: 9))
        danmakuText = ""
    }

    private func startPiP() {
        guard let player, AVPictureInPictureController.isPictureInPictureSupported() else { return }
        let layer = AVPlayerLayer(player: player)
        pipController = AVPictureInPictureController(playerLayer: layer)
        pipController?.startPictureInPicture()
    }
}

/// 右侧玻璃圆按钮 + 下方数字。
private struct GlassIconButton: View {
    let systemName: String
    let count: Int?
    var tint: Color = .white
    let action: () -> Void

    var body: some View {
        VStack(spacing: 2) {
            Button(action: action) {
                Image(systemName: systemName).font(.title3).foregroundStyle(tint)
            }
            .frame(width: 48, height: 48)
            .glassCircle()
            if let count {
                Text("\(count)").font(.caption).foregroundStyle(.white)
            }
        }
    }
}
