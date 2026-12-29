import AVFoundation
import MediaPlayer
import SwiftUI

/// 听抖音：把视频流当歌单，只播声音。
/// - 后台播放：靠 Info.plist / project.yml 里的 UIBackgroundModes = audio。
/// - 锁屏控制：MPNowPlayingInfoCenter + MPRemoteCommandCenter。
/// - 定时停止：sleepTimerSeconds，倒计时到 0 停播。
/// - 跳过直播和图文：只播 kind == .video 的条目。
@MainActor
final class ListenService: ObservableObject {
    @Published var playlist: [Video] = []
    @Published var currentIndex = 0
    @Published var isPlaying = false
    @Published var sleepTimerSeconds: Int? = nil

    private var player: AVPlayer?
    private var timer: Timer?

    var current: Video? {
        guard playlist.indices.contains(currentIndex) else { return nil }
        return playlist[currentIndex]
    }

    func startListening(videos: [Video], startAt index: Int = 0) {
        playlist = videos.filter { $0.kind == .video && !$0.isLive }
        guard !playlist.isEmpty else { return }
        currentIndex = min(index, playlist.count - 1)
        playCurrent()
        setupRemoteCommands()
    }

    func playCurrent() {
        guard let video = current else { return }
        let item = AVPlayerItem(url: video.videoURL)
        if player == nil {
            player = AVPlayer(playerItem: item)
        } else {
            player?.replaceCurrentItem(with: item)
        }
        // 音频会话：后台播放 + 锁屏。
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        player?.play()
        isPlaying = true
        updateNowPlaying()
    }

    func togglePlay() {
        guard let player else { return }
        if isPlaying { player.pause(); isPlaying = false } else { player.play(); isPlaying = true }
        updateNowPlaying()
    }

    func next() {
        guard !playlist.isEmpty else { return }
        currentIndex = (currentIndex + 1) % playlist.count
        playCurrent()
    }

    func previous() {
        guard !playlist.isEmpty else { return }
        currentIndex = (currentIndex - 1 + playlist.count) % playlist.count
        playCurrent()
    }

    func stop() {
        player?.pause()
        isPlaying = false
        timer?.invalidate()
        sleepTimerSeconds = nil
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }

    /// 定时停止：15 / 30 / 60 分钟，或取消（nil）。
    func setSleepTimer(minutes: Int?) {
        timer?.invalidate()
        guard let minutes else { sleepTimerSeconds = nil; return }
        sleepTimerSeconds = minutes * 60
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                sleepTimerSeconds = (sleepTimerSeconds ?? 0) - 1
                if (sleepTimerSeconds ?? 0) <= 0 { self.stop() }
            }
        }
    }

    private func updateNowPlaying() {
        guard let video = current else { return }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = [
            MPMediaItemPropertyTitle: video.title,
            MPMediaItemPropertyArtist: video.author,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0,
        ]
    }

    private func setupRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()
        center.playCommand.addTarget { [weak self] _ in Task { @MainActor in self?.togglePlay() }; return .success }
        center.pauseCommand.addTarget { [weak self] _ in Task { @MainActor in self?.togglePlay() }; return .success }
        center.nextTrackCommand.addTarget { [weak self] _ in Task { @MainActor in self?.next() }; return .success }
        center.previousTrackCommand.addTarget { [weak self] _ in Task { @MainActor in self?.previous() }; return .success }
    }
}
