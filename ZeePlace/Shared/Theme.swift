import SwiftUI

/// Palet warna utama Zee Place: cerah dan ramah anak.
/// Semua warna didefinisikan di sini supaya konsisten di seluruh aplikasi.
enum Theme {
    static let mint = Color(red: 0.45, green: 0.92, blue: 0.72)
    static let kuning = Color(red: 1.00, green: 0.85, blue: 0.30)
    static let oranye = Color(red: 1.00, green: 0.58, blue: 0.25)
    static let biruMuda = Color(red: 0.45, green: 0.78, blue: 1.00)
    static let pink = Color(red: 1.00, green: 0.55, blue: 0.78)
    static let ungu = Color(red: 0.62, green: 0.45, blue: 0.98)
    static let teks = Color.primary

    /// Gradien latar yang menyesuaikan Dark Mode secara otomatis.
    static var latar: LinearGradient {
        LinearGradient(
            colors: [pink.opacity(0.35), biruMuda.opacity(0.35), mint.opacity(0.35)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

/// Tingkat kesulitan yang dipakai bersama oleh ketiga mini-game.
enum Level: String, CaseIterable, Identifiable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"

    var id: String { rawValue }

    var ikon: String {
        switch self {
        case .beginner: return "leaf.fill"
        case .intermediate: return "flame.fill"
        case .advanced: return "bolt.fill"
        }
    }
}
