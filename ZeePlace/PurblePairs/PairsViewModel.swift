import SwiftUI

/// Logika permainan Purble Pairs (MVVM: View hanya menampilkan state ini).
@MainActor
final class PairsViewModel: ObservableObject {
    @Published private(set) var kartu: [PairCard] = []
    @Published private(set) var langkah = 0
    @Published private(set) var pasanganKetemu = 0
    @Published private(set) var sisaWaktu: Int?
    @Published private(set) var menang = false
    @Published private(set) var kalah = false
    @Published var ekspresiBlob: Ekspresi = .netral

    let level: Level
    let config: PairsConfig

    /// Skor tertinggi per level, disimpan dengan @AppStorage (UserDefaults).
    @AppStorage("pairsSkorBeginner") private var skorBeginner = 0
    @AppStorage("pairsSkorIntermediate") private var skorIntermediate = 0
    @AppStorage("pairsSkorAdvanced") private var skorAdvanced = 0

    private var terbuka: [Int] = []
    private var sedangMemeriksa = false
    private var timer: Timer?

    init(level: Level) {
        self.level = level
        self.config = PairsConfig.untuk(level)
        mulaiBaru()
    }

    deinit { timer?.invalidate() }

    /// Skor akhir: makin sedikit langkah dan makin cepat, makin tinggi.
    var skor: Int {
        let dasar = pasanganKetemu * 100
        let bonusWaktu = (sisaWaktu ?? 0) * 2
        return max(0, dasar + bonusWaktu - langkah * 5)
    }

    /// Bintang 1-3 berdasarkan efisiensi langkah.
    var bintang: Int {
        let ideal = config.jumlahPasangan
        if langkah <= ideal + 4 { return 3 }
        if langkah <= ideal * 2 { return 2 }
        return 1
    }

    var skorTertinggi: Int {
        switch level {
        case .beginner: return skorBeginner
        case .intermediate: return skorIntermediate
        case .advanced: return skorAdvanced
        }
    }

    /// Mengacak ulang kartu dan memulai permainan baru.
    func mulaiBaru() {
        timer?.invalidate()
        langkah = 0
        pasanganKetemu = 0
        menang = false
        kalah = false
        terbuka = []
        sedangMemeriksa = false
        ekspresiBlob = .netral
        sisaWaktu = config.batasWaktu

        // Ambil simbol secukupnya, gandakan jadi pasangan, lalu acak.
        let simbol = Array(PairSymbols.semua.shuffled().prefix(config.jumlahPasangan))
        var deck = simbol.flatMap { s in
            [PairCard(simbol: s.0, warna: s.1), PairCard(simbol: s.0, warna: s.1)]
        }
        // Sisipkan tile spesial pengacak pada level Advanced.
        for _ in 0..<config.tileSpesial {
            deck.append(PairCard(simbol: "shuffle", warna: Theme.ungu, spesial: true))
        }
        kartu = deck.shuffled()
        mulaiTimer()
    }

    /// Pemain mengetuk kartu pada indeks tertentu.
    func ketuk(_ indeks: Int) {
        guard !menang, !kalah, !sedangMemeriksa else { return }
        guard kartu.indices.contains(indeks) else { return }
        guard !kartu[indeks].terbuka, !kartu[indeks].cocok else { return }

        Haptics.tap()
        SoundManager.shared.tap()
        kartu[indeks].terbuka = true

        // Tile spesial: mengacak posisi kartu yang belum cocok.
        if kartu[indeks].spesial {
            sedangMemeriksa = true
            ekspresiBlob = .sedih
            Haptics.salah()
            SoundManager.shared.salah()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
                guard let self else { return }
                self.kartu[indeks].cocok = true // tile spesial hilang setelah dipakai
                self.acakSisaKartu()
                self.sedangMemeriksa = false
                self.ekspresiBlob = .netral
            }
            return
        }

        terbuka.append(indeks)
        guard terbuka.count == 2 else { return }

        langkah += 1
        sedangMemeriksa = true
        let a = terbuka[0]
        let b = terbuka[1]

        if kartu[a].simbol == kartu[b].simbol {
            // Cocok: kartu tetap terbuka.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
                guard let self else { return }
                self.kartu[a].cocok = true
                self.kartu[b].cocok = true
                self.pasanganKetemu += 1
                self.ekspresiBlob = .senang
                Haptics.cocok()
                SoundManager.shared.cocok()
                self.terbuka = []
                self.sedangMemeriksa = false
                self.cekMenang()
            }
        } else {
            // Tidak cocok: menutup lagi setelah 1 detik.
            ekspresiBlob = .sedih
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                guard let self else { return }
                self.kartu[a].terbuka = false
                self.kartu[b].terbuka = false
                self.terbuka = []
                self.sedangMemeriksa = false
                self.ekspresiBlob = .netral
            }
        }
    }

    private func acakSisaKartu() {
        // Hanya kartu yang belum cocok dan belum terbuka yang berpindah posisi.
        let indeksBebas = kartu.indices.filter { !kartu[$0].cocok && !kartu[$0].terbuka }
        let isi = indeksBebas.map { kartu[$0] }.shuffled()
        for (posisi, indeks) in indeksBebas.enumerated() {
            kartu[indeks] = isi[posisi]
        }
    }

    private func cekMenang() {
        guard pasanganKetemu == config.jumlahPasangan else { return }
        menang = true
        timer?.invalidate()
        Haptics.menang()
        SoundManager.shared.menang()
        // Simpan skor tertinggi bila rekor baru.
        switch level {
        case .beginner: skorBeginner = max(skorBeginner, skor)
        case .intermediate: skorIntermediate = max(skorIntermediate, skor)
        case .advanced: skorAdvanced = max(skorAdvanced, skor)
        }
    }

    private func mulaiTimer() {
        guard config.batasWaktu != nil else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, !self.menang, !self.kalah else { return }
                guard let sisa = self.sisaWaktu else { return }
                if sisa <= 1 {
                    self.sisaWaktu = 0
                    self.kalah = true
                    self.ekspresiBlob = .sedih
                    self.timer?.invalidate()
                    Haptics.salah()
                    SoundManager.shared.salah()
                } else {
                    self.sisaWaktu = sisa - 1
                }
            }
        }
    }
}
