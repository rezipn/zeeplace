import SwiftUI

/// Logika permainan Purble Shop: tebak pola rahasia ala Mastermind.
@MainActor
final class ShopViewModel: ObservableObject {
    @Published private(set) var riwayat: [ShopGuess] = []
    /// Tebakan yang sedang disusun pemain; nil berarti slot masih kosong.
    @Published var tebakan: [ShopWarna?]
    /// Slot yang sedang aktif dipilih dari palet.
    @Published var slotAktif = 0
    @Published private(set) var menang = false
    @Published private(set) var kalah = false
    @Published var ekspresiBlob: Ekspresi = .netral

    let level: Level
    let config: ShopConfig

    /// Skor tertinggi per level, disimpan dengan @AppStorage (UserDefaults).
    @AppStorage("shopSkorBeginner") private var skorBeginner = 0
    @AppStorage("shopSkorIntermediate") private var skorIntermediate = 0
    @AppStorage("shopSkorAdvanced") private var skorAdvanced = 0

    private var rahasia: [ShopWarna] = []

    init(level: Level) {
        self.level = level
        self.config = ShopConfig.untuk(level)
        self.tebakan = Array(repeating: nil, count: config.slot)
        mulaiBaru()
    }

    /// Palet warna yang tersedia pada level ini.
    var palet: [ShopWarna] {
        Array(ShopWarna.allCases.prefix(config.jumlahWarna))
    }

    var sisaPercobaan: Int {
        config.percobaanMaks - riwayat.count
    }

    /// Tombol Cek aktif hanya bila semua slot terisi.
    var siapCek: Bool {
        !menang && !kalah && tebakan.allSatisfy { $0 != nil }
    }

    /// Pola rahasia hanya dibuka saat kalah (untuk layar hasil).
    var polaRahasia: [ShopWarna] { rahasia }

    /// Skor: sisa percobaan dan level menentukan besarnya.
    var skor: Int {
        guard menang else { return 0 }
        let dasar: Int
        switch level {
        case .beginner: dasar = 300
        case .intermediate: dasar = 500
        case .advanced: dasar = 800
        }
        return dasar + sisaPercobaan * 50
    }

    var skorTertinggi: Int {
        switch level {
        case .beginner: return skorBeginner
        case .intermediate: return skorIntermediate
        case .advanced: return skorAdvanced
        }
    }

    /// Membuat pola rahasia baru dan mengosongkan riwayat.
    func mulaiBaru() {
        riwayat = []
        tebakan = Array(repeating: nil, count: config.slot)
        slotAktif = 0
        menang = false
        kalah = false
        ekspresiBlob = .netral

        if config.bolehUlang {
            rahasia = (0..<config.slot).map { _ in palet.randomElement()! }
        } else {
            rahasia = Array(palet.shuffled().prefix(config.slot))
        }
    }

    /// Pemain memilih slot yang akan diisi berikutnya.
    func pilihSlot(_ indeks: Int) {
        guard tebakan.indices.contains(indeks) else { return }
        slotAktif = indeks
        Haptics.tap()
    }

    /// Pemain mengetuk warna di palet: mengisi slot aktif lalu maju ke slot kosong berikutnya.
    func pilihWarna(_ warna: ShopWarna) {
        guard !menang, !kalah else { return }
        Haptics.tap()
        SoundManager.shared.tap()
        tebakan[slotAktif] = warna
        if let kosong = tebakan.firstIndex(where: { $0 == nil }) {
            slotAktif = kosong
        }
    }

    /// Mengosongkan tebakan yang sedang disusun.
    func hapusTebakan() {
        tebakan = Array(repeating: nil, count: config.slot)
        slotAktif = 0
        Haptics.tap()
    }

    /// Memeriksa tebakan terhadap pola rahasia (aturan Mastermind).
    func cek() {
        guard siapCek else { return }
        let pilihan = tebakan.compactMap { $0 }

        // Hitung yang benar warna dan posisi.
        var benarPosisi = 0
        var sisaRahasia: [ShopWarna] = []
        var sisaTebakan: [ShopWarna] = []
        for i in 0..<config.slot {
            if pilihan[i] == rahasia[i] {
                benarPosisi += 1
            } else {
                sisaRahasia.append(rahasia[i])
                sisaTebakan.append(pilihan[i])
            }
        }
        // Dari sisanya, hitung warna yang benar tapi posisi salah.
        var benarWarna = 0
        for warna in sisaTebakan {
            if let indeks = sisaRahasia.firstIndex(of: warna) {
                benarWarna += 1
                sisaRahasia.remove(at: indeks)
            }
        }

        riwayat.append(ShopGuess(pilihan: pilihan, benarPosisi: benarPosisi, benarWarna: benarWarna))

        if benarPosisi == config.slot {
            menang = true
            ekspresiBlob = .senang
            Haptics.menang()
            SoundManager.shared.menang()
            switch level {
            case .beginner: skorBeginner = max(skorBeginner, skor)
            case .intermediate: skorIntermediate = max(skorIntermediate, skor)
            case .advanced: skorAdvanced = max(skorAdvanced, skor)
            }
        } else if riwayat.count >= config.percobaanMaks {
            kalah = true
            ekspresiBlob = .sedih
            Haptics.salah()
            SoundManager.shared.salah()
        } else {
            ekspresiBlob = benarPosisi > 0 ? .senang : .netral
            Haptics.tap()
            SoundManager.shared.tap()
            tebakan = Array(repeating: nil, count: config.slot)
            slotAktif = 0
        }
    }
}
