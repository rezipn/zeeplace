import SwiftUI

/// Bentuk loyang kue.
enum BentukKue: String, CaseIterable, Identifiable {
    case bulat = "Bulat"
    case kotak = "Kotak"
    case hati = "Hati"
    var id: String { rawValue }
    var ikon: String {
        switch self {
        case .bulat: return "circle.fill"
        case .kotak: return "square.fill"
        case .hati: return "heart.fill"
        }
    }
}

/// Rasa adonan kue.
enum RasaKue: String, CaseIterable, Identifiable {
    case cokelat = "Cokelat"
    case vanila = "Vanila"
    case stroberi = "Stroberi"
    case matcha = "Matcha"
    var id: String { rawValue }
    var warna: Color {
        switch self {
        case .cokelat: return Color(red: 0.49, green: 0.18, blue: 0.07)
        case .vanila: return Color(red: 0.99, green: 0.90, blue: 0.54)
        case .stroberi: return Color(red: 0.98, green: 0.65, blue: 0.80)
        case .matcha: return Color(red: 0.53, green: 0.94, blue: 0.67)
        }
    }
}

/// Warna icing di atas kue.
enum IcingKue: String, CaseIterable, Identifiable {
    case pink = "Pink"
    case biru = "Biru"
    case ungu = "Ungu"
    case putih = "Putih"
    case kuning = "Kuning"
    var id: String { rawValue }
    var warna: Color {
        switch self {
        case .pink: return Theme.pink
        case .biru: return Theme.biruMuda
        case .ungu: return Theme.ungu
        case .putih: return .white
        case .kuning: return Theme.kuning
        }
    }
}

/// Topping terakhir di atas kue.
enum ToppingKue: String, CaseIterable, Identifiable {
    case ceri = "Ceri"
    case stroberi = "Stroberi"
    case lilin = "Lilin"
    case bintang = "Bintang"
    var id: String { rawValue }
    var ikon: String {
        switch self {
        case .ceri: return "circle.fill"
        case .stroberi: return "heart.fill"
        case .lilin: return "flame.fill"
        case .bintang: return "star.fill"
        }
    }
    var warna: Color {
        switch self {
        case .ceri: return Color(red: 0.86, green: 0.15, blue: 0.15)
        case .stroberi: return Theme.pink
        case .lilin: return Theme.oranye
        case .bintang: return Theme.kuning
        }
    }
}

/// Pesanan pelanggan yang harus dibuat persis.
struct CakeOrder: Equatable {
    let bentuk: BentukKue
    let rasa: RasaKue
    let icing: IcingKue
    let topping: ToppingKue

    var deskripsi: String {
        "Kue \(bentuk.rawValue.lowercased()) rasa \(rasa.rawValue.lowercased()), icing \(icing.rawValue.lowercased()), topping \(topping.rawValue.lowercased())"
    }
}

/// Tahapan pembuatan kue di ban berjalan.
enum TahapKue: Equatable {
    case pilihLoyang
    case isiAdonan
    case memanggang
    case beriIcing
    case beriTopping
    case siapSaji
}

/// Konfigurasi tiap level Comfy Cakes.
struct CakesConfig {
    /// Jumlah varian tiap kategori yang bisa muncul di pesanan.
    let varian: Int
    /// Kecepatan ban berjalan (detik per putaran animasi; makin kecil makin cepat).
    let kecepatanBan: Double
    /// Batas waktu total dalam detik; nil berarti tanpa batas.
    let batasWaktu: Int?
    /// Target jumlah kue benar untuk menang.
    let targetKue: Int
    /// Batas kesalahan maksimum sebelum kalah.
    let maksSalah: Int

    static func untuk(_ level: Level) -> CakesConfig {
        switch level {
        case .beginner:
            return CakesConfig(varian: 2, kecepatanBan: 2.6, batasWaktu: nil, targetKue: 5, maksSalah: 5)
        case .intermediate:
            return CakesConfig(varian: 3, kecepatanBan: 1.9, batasWaktu: 180, targetKue: 8, maksSalah: 4)
        case .advanced:
            return CakesConfig(varian: 4, kecepatanBan: 1.3, batasWaktu: 150, targetKue: 10, maksSalah: 3)
        }
    }
}
