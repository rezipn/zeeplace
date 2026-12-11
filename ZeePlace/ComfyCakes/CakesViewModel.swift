import SwiftUI

/// Logika permainan Comfy Cakes: merakit kue sesuai pesanan di ban berjalan.
@MainActor
final class CakesViewModel: ObservableObject {
    @Published private(set) var pesanan: CakeOrder
    @Published private(set) var tahap: TahapKue = .pilihLoyang
    @Published private(set) var bentukDipilih: BentukKue?
    @Published private(set) var rasaDipilih: RasaKue?
    @Published private(set) var icingDipilih: IcingKue?
    @Published private(set) var toppingDipilih: ToppingKue?
    /// Kemajuan memanggang 0...1; zona matang sempurna 0,55...0,85.
    @Published private(set) var kemajuanOven: Double = 0
    @Published private(set) var matangSempurna = false
    @Published private(set) var skor = 0
    @Published private(set) var kueBenar = 0
    @Published private(set) var kesalahan = 0
    @Published private(set) var sisaWaktu: Int?
    @Published private(set) var menang = false
    @Published private(set) var kalah = false
    @Published var ekspresiBlob: Ekspresi = .netral
    @Published var pesanTerakhir = ""

    let level: Level
    let config: CakesConfig

    /// Skor tertinggi per level, disimpan dengan @AppStorage (UserDefaults).
    @AppStorage("cakesSkorBeginner") private var skorBeginner = 0
    @AppStorage("cakesSkorIntermediate") private var skorIntermediate = 0
    @AppStorage("cakesSkorAdvanced") private var skorAdvanced = 0

    private var timerOven: Timer?
    private var timerPermainan: Timer?

    init(level: Level) {
        self.level = level
        self.config = CakesConfig.untuk(level)
        self.pesanan = CakeOrder(bentuk: .bulat, rasa: .cokelat, icing: .pink, topping: .ceri)
        mulaiBaru()
    }

    deinit {
        timerOven?.invalidate()
        timerPermainan?.invalidate()
    }

    var skorTertinggi: Int {
        switch level {
        case .beginner: return skorBeginner
        case .intermediate: return skorIntermediate
        case .advanced: return skorAdvanced
        }
    }

    /// Varian yang tersedia sesuai level.
    var bentukTersedia: [BentukKue] { Array(BentukKue.allCases.prefix(min(config.varian, BentukKue.allCases.count))) }
    var rasaTersedia: [RasaKue] { Array(RasaKue.allCases.prefix(config.varian)) }
    var icingTersedia: [IcingKue] { Array(IcingKue.allCases.prefix(config.varian + 1)) }
    var toppingTersedia: [ToppingKue] { Array(ToppingKue.allCases.prefix(config.varian)) }

    /// Memulai permainan dari awal.
    func mulaiBaru() {
        timerOven?.invalidate()
        timerPermainan?.invalidate()
        skor = 0
        kueBenar = 0
        kesalahan = 0
        menang = false
        kalah = false
        sisaWaktu = config.batasWaktu
        pesanTerakhir = ""
        pesananBaru()
        mulaiTimerPermainan()
    }

    /// Pesanan acak baru dan kue dikosongkan.
    private func pesananBaru() {
        pesanan = CakeOrder(
            bentuk: bentukTersedia.randomElement()!,
            rasa: rasaTersedia.randomElement()!,
            icing: icingTersedia.randomElement()!,
            topping: toppingTersedia.randomElement()!
        )
        kosongkanKue()
    }

    private func kosongkanKue() {
        tahap = .pilihLoyang
        bentukDipilih = nil
        rasaDipilih = nil
        icingDipilih = nil
        toppingDipilih = nil
        kemajuanOven = 0
        matangSempurna = false
        ekspresiBlob = .netral
    }

    // MARK: - Langkah pembuatan

    func pilihLoyang(_ bentuk: BentukKue) {
        guard tahap == .pilihLoyang, !menang, !kalah else { return }
        bentukDipilih = bentuk
        tahap = .isiAdonan
        bunyiTap()
    }

    func isiAdonan(_ rasa: RasaKue) {
        guard tahap == .isiAdonan else { return }
        rasaDipilih = rasa
        tahap = .memanggang
        bunyiTap()
    }

    /// Memasukkan kue ke oven; kemajuan naik terus sampai dikeluarkan.
    func masukOven() {
        guard tahap == .memanggang, timerOven == nil else { return }
        bunyiTap()
        kemajuanOven = 0
        timerOven = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.kemajuanOven = min(1.2, self.kemajuanOven + 0.012)
                if self.kemajuanOven >= 1.2 {
                    // Terlalu lama: kue gosong dan harus dibuang.
                    self.timerOven?.invalidate()
                    self.timerOven = nil
                    self.kueRusak(pesan: "Yah, kuenya gosong! 🔥")
                }
            }
        }
    }

    /// Mengeluarkan kue dari oven; hasil tergantung zona kemajuan.
    func keluarOven() {
        guard tahap == .memanggang, timerOven != nil else { return }
        timerOven?.invalidate()
        timerOven = nil
        bunyiTap()
        switch kemajuanOven {
        case ..<0.4:
            kueRusak(pesan: "Kurang matang, adonannya masih mentah! 😖")
        case 0.55...0.85:
            matangSempurna = true
            tahap = .beriIcing
            ekspresiBlob = .senang
            pesanTerakhir = "Matang sempurna! ✨"
            Haptics.cocok()
            SoundManager.shared.cocok()
        case 0.4..<0.55, 0.85...1.0:
            matangSempurna = false
            tahap = .beriIcing
            pesanTerakhir = "Matang, tapi tidak sempurna."
        default:
            kueRusak(pesan: "Kuenya gosong! 🔥")
        }
    }

    func beriIcing(_ icing: IcingKue) {
        guard tahap == .beriIcing else { return }
        icingDipilih = icing
        tahap = .beriTopping
        bunyiTap()
    }

    func beriTopping(_ topping: ToppingKue) {
        guard tahap == .beriTopping else { return }
        toppingDipilih = topping
        tahap = .siapSaji
        bunyiTap()
    }

    /// Membuang kue saat ini ke tempat sampah (tanpa hukuman kesalahan).
    func buangKue() {
        guard !menang, !kalah else { return }
        timerOven?.invalidate()
        timerOven = nil
        Haptics.tap()
        SoundManager.shared.tap()
        pesanTerakhir = "Kue dibuang. Buat yang baru ya!"
        kosongkanKue()
    }

    /// Menyajikan kue ke pelanggan dan menilai kecocokannya dengan pesanan.
    func sajikan() {
        guard tahap == .siapSaji else { return }
        let cocok = bentukDipilih == pesanan.bentuk
            && rasaDipilih == pesanan.rasa
            && icingDipilih == pesanan.icing
            && toppingDipilih == pesanan.topping

        if cocok {
            let poin = matangSempurna ? 150 : 100
            skor += poin
            kueBenar += 1
            ekspresiBlob = .senang
            pesanTerakhir = "Pelanggan senang! +\(poin) poin 🎉"
            Haptics.cocok()
            SoundManager.shared.cocok()
            if kueBenar >= config.targetKue {
                menang = true
                timerPermainan?.invalidate()
                Haptics.menang()
                SoundManager.shared.menang()
                simpanSkorTertinggi()
                return
            }
        } else {
            kesalahan += 1
            ekspresiBlob = .sedih
            pesanTerakhir = "Pesanan tidak cocok. Kesalahan \(kesalahan)/\(config.maksSalah)."
            Haptics.salah()
            SoundManager.shared.salah()
            if kesalahan >= config.maksSalah {
                kalah = true
                timerPermainan?.invalidate()
                return
            }
        }
        pesananBaru()
    }

    // MARK: - Bantuan

    private func kueRusak(pesan: String) {
        kesalahan += 1
        ekspresiBlob = .sedih
        pesanTerakhir = pesan + " Kesalahan \(kesalahan)/\(config.maksSalah)."
        Haptics.salah()
        SoundManager.shared.salah()
        if kesalahan >= config.maksSalah {
            kalah = true
            timerPermainan?.invalidate()
        } else {
            kosongkanKue()
        }
    }

    private func bunyiTap() {
        Haptics.tap()
        SoundManager.shared.tap()
    }

    private func simpanSkorTertinggi() {
        switch level {
        case .beginner: skorBeginner = max(skorBeginner, skor)
        case .intermediate: skorIntermediate = max(skorIntermediate, skor)
        case .advanced: skorAdvanced = max(skorAdvanced, skor)
        }
    }

    private func mulaiTimerPermainan() {
        guard config.batasWaktu != nil else { return }
        timerPermainan = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, !self.menang, !self.kalah else { return }
                guard let sisa = self.sisaWaktu else { return }
                if sisa <= 1 {
                    self.sisaWaktu = 0
                    self.kalah = true
                    self.ekspresiBlob = .sedih
                    self.timerPermainan?.invalidate()
                    self.timerOven?.invalidate()
                    Haptics.salah()
                    SoundManager.shared.salah()
                } else {
                    self.sisaWaktu = sisa - 1
                }
            }
        }
    }
}
