import SwiftUI

/// Layar permainan Purble Pairs.
struct PairsView: View {
    @StateObject private var vm: PairsViewModel
    @Environment(\.dismiss) private var dismiss

    init(level: Level) {
        _vm = StateObject(wrappedValue: PairsViewModel(level: level))
    }

    var body: some View {
        ZStack {
            Theme.latar.ignoresSafeArea()

            VStack(spacing: 16) {
                kepala
                papan
                Spacer(minLength: 0)
            }
            .padding()

            if vm.menang { layarMenang }
            if vm.menang { ConfettiView() }
            if vm.kalah { layarKalah }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    Haptics.tap()
                    dismiss()
                } label: {
                    Label("Menu", systemImage: "house.fill")
                        .font(.headline.bold())
                }
            }
        }
    }

    /// Kepala layar: blob berpita, langkah, pasangan, dan timer.
    private var kepala: some View {
        HStack(spacing: 14) {
            BlobCharacter(warna: Theme.pink, ekspresi: vm.ekspresiBlob, aksesori: .pita, ukuran: 86)
            VStack(alignment: .leading, spacing: 6) {
                Text("Purble Pairs")
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                Text(vm.level.rawValue)
                    .font(.subheadline.bold())
                    .foregroundStyle(.secondary)
                HStack(spacing: 10) {
                    Label("\(vm.langkah) langkah", systemImage: "hand.tap.fill")
                    Label("\(vm.pasanganKetemu)/\(vm.config.jumlahPasangan)", systemImage: "heart.fill")
                    if let sisa = vm.sisaWaktu {
                        Label(formatWaktu(sisa), systemImage: "timer")
                            .foregroundStyle(sisa <= 15 ? .red : .primary)
                    }
                }
                .font(.footnote.bold())
            }
            Spacer()
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
    }

    /// Papan kartu adaptif mengikuti lebar layar.
    private var papan: some View {
        GeometryReader { geo in
            let jarak: CGFloat = 10
            let lebarKartu = (geo.size.width - jarak * CGFloat(vm.config.kolom - 1)) / CGFloat(vm.config.kolom)
            let kolom = Array(
                repeating: GridItem(.fixed(lebarKartu), spacing: jarak),
                count: vm.config.kolom
            )
            LazyVGrid(columns: kolom, spacing: jarak) {
                ForEach(Array(vm.kartu.enumerated()), id: \.element.id) { indeks, kartu in
                    KartuView(kartu: kartu)
                        .frame(width: lebarKartu, height: lebarKartu * 1.18)
                        .onTapGesture { vm.ketuk(indeks) }
                }
            }
        }
    }

    private var layarMenang: some View {
        lapisanHasil(
            judul: "Hebat! 🎉",
            pesan: "Semua pasangan ketemu dalam \(vm.langkah) langkah.",
            tampilBintang: true
        )
    }

    private var layarKalah: some View {
        lapisanHasil(
            judul: "Waktu Habis ⏰",
            pesan: "Kamu menemukan \(vm.pasanganKetemu) dari \(vm.config.jumlahPasangan) pasangan. Coba lagi ya!",
            tampilBintang: false
        )
    }

    /// Lapisan hasil akhir: skor, bintang, skor tertinggi, dan tombol main lagi.
    private func lapisanHasil(judul: String, pesan: String, tampilBintang: Bool) -> some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
            VStack(spacing: 16) {
                BlobCharacter(
                    warna: Theme.pink,
                    ekspresi: tampilBintang ? .senang : .sedih,
                    aksesori: .pita,
                    ukuran: 120
                )
                Text(judul)
                    .font(.system(size: 32, weight: .heavy, design: .rounded))
                Text(pesan)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)

                if tampilBintang {
                    HStack(spacing: 8) {
                        ForEach(1...3, id: \.self) { i in
                            Image(systemName: i <= vm.bintang ? "star.fill" : "star")
                                .font(.system(size: 38))
                                .foregroundStyle(Theme.kuning)
                                .scaleEffect(i <= vm.bintang ? 1.15 : 0.9)
                        }
                    }
                    Text("Skor: \(vm.skor)")
                        .font(.title2.bold())
                    Text("Skor tertinggi: \(vm.skorTertinggi)")
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)
                }

                BigButton(judul: "Main Lagi", ikon: "arrow.clockwise", warna: Theme.pink) {
                    vm.mulaiBaru()
                }
                Button("Kembali ke Menu") { dismiss() }
                    .font(.headline.bold())
            }
            .padding(26)
            .background(.ultraThickMaterial, in: RoundedRectangle(cornerRadius: 34, style: .continuous))
            .padding(22)
            .transition(.scale.combined(with: .opacity))
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.7), value: vm.menang)
    }

    private func formatWaktu(_ detik: Int) -> String {
        String(format: "%d:%02d", detik / 60, detik % 60)
    }
}

/// Satu kartu dengan animasi flip 3D.
private struct KartuView: View {
    let kartu: PairCard

    var body: some View {
        ZStack {
            // Sisi belakang kartu
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Theme.ungu.gradient)
                .overlay {
                    Image(systemName: "sparkles")
                        .font(.title.bold())
                        .foregroundStyle(.white.opacity(0.9))
                }
                .opacity(kartu.terbuka || kartu.cocok ? 0 : 1)

            // Sisi depan kartu
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(kartu.cocok ? Theme.mint.opacity(0.35) : Color.white)
                .overlay {
                    Image(systemName: kartu.simbol)
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(kartu.warna)
                        .scaleEffect(kartu.cocok ? 1.18 : 1)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(kartu.cocok ? Theme.mint : Theme.ungu.opacity(0.35), lineWidth: 3)
                }
                .opacity(kartu.terbuka || kartu.cocok ? 1 : 0)
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
        }
        .rotation3DEffect(
            .degrees(kartu.terbuka || kartu.cocok ? 180 : 0),
            axis: (x: 0, y: 1, z: 0),
            perspective: 0.45
        )
        .animation(.spring(response: 0.5, dampingFraction: 0.72), value: kartu.terbuka)
        .animation(.spring(response: 0.5, dampingFraction: 0.6), value: kartu.cocok)
        .shadow(color: .black.opacity(0.14), radius: 8, y: 5)
    }
}

#Preview {
    NavigationStack {
        PairsView(level: .beginner)
    }
}
