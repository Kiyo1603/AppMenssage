import AVFoundation

class AudioManager {
    static var player: AVQueuePlayer?
    static var looper: AVPlayerLooper?

    static func playEmergencySound() {
        guard let url = Bundle.main.url(forResource: "facility-siren-loopable-100687", withExtension: "mp3") else {
            print("❌ No se encontró el audio")
            return
        }

        let item = AVPlayerItem(url: url)
        let queuePlayer = AVQueuePlayer(playerItem: item)
        looper = AVPlayerLooper(player: queuePlayer, templateItem: item)
        player = queuePlayer
        player?.play()

        print("✅ Alarma reproduciéndose con AVPlayer")
    }

    static func stopEmergencySound() {
        player?.pause()
        player = nil
        looper = nil
        print("⏹️ Alarma detenida")
    }
}
