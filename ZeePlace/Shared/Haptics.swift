import UIKit

/// Pembungkus haptic feedback sederhana.
enum Haptics {
    static func tap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
    static func cocok() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
    static func salah() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
    static func menang() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        }
    }
}
