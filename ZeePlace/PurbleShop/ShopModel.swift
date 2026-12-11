import SwiftUI

/// Warna yang bisa dipakai dalam pola rahasia Purble Shop.
enum ShopWarna: Int, CaseIterable, Identifiable {
    case merah, biru, hijau, kuning, ungu, pink, oranye, mint

    var id: Int { rawValue }

    var nama: String {
        switch self {
        case .merah: return "Merah"
        case .biru: return "Biru"
        case .hijau: return "Hijau"
        case .kuning: return "Kuning"
        case .ungu: return "Ungu"
        case .pink: return "Pink"
        case .oranye: return "Oranye"
        case .mint: return "Mint"
        }
    }

    var warna: Color {
        switch self {
        case .merah: return Color(red: 0.94, green: 0.27, blue: 0.27)
        case .biru: return Theme.biruMuda
        case .hijau: return Color(red: 0.22, green: 0.77, blue: 0.40)
        case .kuning: return Theme.kuning
        case .ungu: return Theme.ungu
        case .pink: return Theme.pink
        case .oranye: return Theme.oranye
        case .mint: return Theme.mint
        }
    }
}

/// Konfigurasi tiap level Purble Shop.
struct ShopConfig {
    /// Jumlah slot pola rahasia.
    let slot: Int
    /// Jumlah warna yang tersedia di palet.
    let jumlahWarna: Int
    /// Apakah warna boleh berulang dalam pola rahasia.
    let bolehUlang: Bool
    /// Jumlah percobaan maksimum.
    let percobaanMaks: Int

    static func untuk(_ level: Level) -> ShopConfig {
        switch level {
        case .beginner:
            return ShopConfig(slot: 3, jumlahWarna: 4, bolehUlang: false, percobaanMaks: 8)
        case .intermediate:
            return ShopConfig(slot: 4, jumlahWarna: 6, bolehUlang: false, percobaanMaks: 8)
        case .advanced:
            return ShopConfig(slot: 5, jumlahWarna: 8, bolehUlang: true, percobaanMaks: 10)
        }
    }
}

/// Satu baris riwayat tebakan beserta petunjuknya.
struct ShopGuess: Identifiable {
    let id = UUID()
    let pilihan: [ShopWarna]
    /// Jumlah warna yang benar DAN posisinya benar.
    let benarPosisi: Int
    /// Jumlah warna yang benar TAPI posisinya salah.
    let benarWarna: Int
}
