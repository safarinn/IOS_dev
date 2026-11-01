import UIKit
import AVFoundation

final class ViewController: UIViewController, AVAudioPlayerDelegate {
    @IBOutlet private weak var coverImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var artistLabel: UILabel!
    @IBOutlet private weak var playPauseButton: UIButton!
    private let tracks = TrackLibrary.tracks
    private var currentIndex = 0
    private var player: AVAudioPlayer?
    private var interruptionObserver: NSObjectProtocol?

    override func viewDidLoad() {
        super.viewDidLoad()
        coverImageView.layer.cornerRadius = 12
        coverImageView.clipsToBounds = true
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch { print("Audio session: \(error.localizedDescription)") }
        interruptionObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification, object: nil, queue: .main
        ) { [weak self] _ in
            self?.player?.pause()
            self?.refreshScreen()
        }
        loadTrack(autoplay: false)
    }

    deinit {
        if let observer = interruptionObserver { NotificationCenter.default.removeObserver(observer) }
    }

    @IBAction private func togglePlayback(_ sender: UIButton) {
        guard let player else { loadTrack(autoplay: true); return }
        if player.isPlaying { player.pause() } else { player.play() }
        refreshScreen()
    }

    @IBAction private func previousTrack(_ sender: UIButton) { moveTrack(by: -1) }
    @IBAction private func nextTrack(_ sender: UIButton) { moveTrack(by: 1) }

    private func moveTrack(by offset: Int, autoplay: Bool? = nil) {
        guard !tracks.isEmpty else { return }
        let shouldPlay = autoplay ?? (player?.isPlaying ?? false)
        currentIndex = (currentIndex + offset + tracks.count) % tracks.count
        loadTrack(autoplay: shouldPlay)
    }

    private func loadTrack(autoplay: Bool) {
        player?.stop()
        player = nil
        guard !tracks.isEmpty else { return }
        let track = tracks[currentIndex]
        defer { refreshScreen() }
        guard let url = Bundle.main.url(forResource: track.fileName, withExtension: "mp3") else {
            reportError("Missing audio file: \(track.fileName).mp3")
            return
        }
        do {
            let audio = try AVAudioPlayer(contentsOf: url)
            audio.delegate = self
            audio.prepareToPlay()
            player = audio
            if autoplay { audio.play() }
        } catch { reportError("Cannot play \(track.title): \(error.localizedDescription)") }
    }

    private func refreshScreen() {
        guard !tracks.isEmpty else { return }
        let track = tracks[currentIndex]
        titleLabel.text = track.title
        artistLabel.text = track.artist
        coverImageView.image = UIImage(named: track.coverImageName)
        coverImageView.accessibilityLabel = "Cover for \(track.title)"
        let playing = player?.isPlaying ?? false
        playPauseButton.setImage(UIImage(systemName: playing ? "pause.fill" : "play.fill"), for: .normal)
        playPauseButton.accessibilityLabel = playing ? "Pause" : "Play"
    }

    private func reportError(_ message: String) {
        print(message)
        let alert = UIAlertController(title: "Playback unavailable", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        DispatchQueue.main.async { [weak self] in self?.present(alert, animated: true) }
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        moveTrack(by: 1, autoplay: true)
    }

    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        player.stop()
        refreshScreen()
        reportError(error?.localizedDescription ?? "The audio file could not be decoded.")
    }
}
