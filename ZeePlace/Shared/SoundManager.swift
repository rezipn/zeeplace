import AudioToolbox
import SwiftUI

/// Efek suara sederhana memakai system sound bawaan iOS.
/// Tidak ada berkas audio eksternal dan tidak ada audio berhak cipta.
final class SoundManager: ObservableObject {
    static let shared = SoundManager()

    /// Status mute disimpan permanen dengan @AppStorage.
    @AppStorage("suaraMute") var mute: Bool = false

    private init() {}

    private func mainkan(_ id: SystemSoundID) {
        guard !mute else { return }
        AudioServicesPlaySystemSound(id)
    }

    func tap() { mainkan(1104) }      // bunyi ketuk ringan
    func cocok() { mainkan(1025) }    // bunyi berhasil
    func salah() { mainkan(1053) }    // bunyi peringatan lembut
    func menang() {
        // Tiga bunyi berurutan sebagai fanfare sederhana.
        mainkan(1025)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) { [weak self] in self?.mainkan(1025) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.44) { [weak self] in self?.mainkan(1025) }
    }
}
