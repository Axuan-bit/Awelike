import SwiftUI

/// 听抖音：把视频流当歌单，只播声音。
/// 控制条用液态玻璃胶囊；锁屏切换靠 ListenService 的 MPRemoteCommandCenter。
struct ListenView: View {
    @EnvironmentObject var feed: FeedService
    @EnvironmentObject var listen: ListenService
    @State private var sleepChoice: Int? = nil

    var body: some View {
        VStack(spacing: 20) {
            Text("听抖音").font(.largeTitle.bold()).foregroundStyle(.white).padding(.top, 54)
            if let current = listen.current {
                Text(current.title).font(.headline).foregroundStyle(.white).multilineTextAlignment(.center)
                Text("@\(current.author)").foregroundStyle(.white.opacity(0.7))
            } else {
                Text("还没开始听\n点下面“开始听”，把推荐流当歌单播")
                    .multilineTextAlignment(.center).foregroundStyle(.white.opacity(0.7))
            }
            Spacer()
            // 玻璃播放控制条。
            HStack(spacing: 24) {
                Button { listen.previous() } label: { Image(systemName: "backward.fill").font(.title2).foregroundStyle(.white) }
                Button { listen.togglePlay() } label: {
                    Image(systemName: listen.isPlaying ? "pause.fill" : "play.fill").font(.title).foregroundStyle(.white)
                }
                Button { listen.next() } label: { Image(systemName: "forward.fill").font(.title2).foregroundStyle(.white) }
            }
            .padding(.horizontal, 28).padding(.vertical, 16)
            .glassCapsule()

            // 定时停止。
            HStack(spacing: 8) {
                Text("定时停止").foregroundStyle(.white.opacity(0.8))
                ForEach([15, 30, 60] as [Int], id: \.self) { min in
                    Button("\(min) 分钟") { sleepChoice = min; listen.setSleepTimer(minutes: min) }
                        .font(.caption.bold()).foregroundStyle(.white)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(sleepChoice == min ? Color.white.opacity(0.3) : Color.clear, in: Capsule())
                }
                Button("取消") { sleepChoice = nil; listen.setSleepTimer(minutes: nil) }
                    .font(.caption).foregroundStyle(.white.opacity(0.7))
            }
            if let seconds = listen.sleepTimerSeconds {
                Text("还有 \(seconds / 60) 分 \(seconds % 60) 秒停止").font(.caption).foregroundStyle(.white.opacity(0.6))
            }

            Button("开始听推荐流") {
                Task { await feed.load(tab: .recommend); listen.startListening(videos: feed.videos) }
            }
            .font(.headline).foregroundStyle(.black)
            .padding(.horizontal, 28).padding(.vertical, 12)
            .background(.white, in: Capsule())
            Spacer()
        }
        .padding()
        .background(Color.black)
    }
}
