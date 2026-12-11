import SwiftUI

/// Satu kartu pada permainan Purble Pairs.
struct PairCard: Identifiable {
    let id = UUID()
    /// Nama SF Symbol yang menjadi gambar kartu.
    let simbol: String
    /// Warna gambar kartu.
    let warna: Color
    var terbuka = false
    var cocok = false
    /// Tile spesial pengacak posisi (hanya level Advanced).
    var spesial = false
}

/// Konfigurasi tiap level Purble Pairs.
struct PairsConfig {
    let kolom: Int
    let baris: Int
    /// Batas waktu dalam detik; nil berarti tanpa batas.
    let batasWaktu: Int?
    /// Jumlah tile spesial pengacak.
    let tileSpesial: Int

    var jumlahPasangan: Int { kolom * baris / 2 }

    static func untuk(_ level: Level) -> PairsConfig {
        switch level {
        case .beginner:
            return PairsConfig(kolom: 4, baris: 3, batasWaktu: nil, tileSpesial: 0)
        case .intermediate:
            return PairsConfig(kolom: 4, baris: 4, batasWaktu: 120, tileSpesial: 0)
        case .advanced:
            return PairsConfig(kolom: 6, baris: 4, batasWaktu: 150, tileSpesial: 2)
        }
    }
}

/// Kumpulan simbol lucu dari SF Symbols beserta warnanya.
enum PairSymbols {
    static let semua: [(String, Color)] = [
        ("star.fill", Theme.kuning),
        ("heart.fill", Theme.pink),
        ("leaf.fill", Theme.mint),
        ("sun.max.fill", Theme.oranye),
        ("moon.fill", Theme.ungu),
        ("cloud.fill", Theme.biruMuda),
        ("bolt.fill", Theme.kuning),
        ("snowflake", Theme.biruMuda),
        ("flame.fill", Theme.oranye),
        ("drop.fill", Theme.biruMuda),
        ("music.note", Theme.pink),
        ("gift.fill", Theme.ungu)
    ]
}
