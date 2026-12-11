import SwiftUI

/// Menu utama: judul, tiga tombol mini-game, pilihan level, dan mute suara.
struct MainMenuView: View {
    @ObservedObject private var suara = SoundManager.shared
    @State private var level: Level = .beginner
    @State private var tujuan: Tujuan?

    /// Tujuan navigasi dari menu utama.
    private enum Tujuan: Identifiable {
        case pairs, shop, cakes
        var id: Int { hashValue }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.latar.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 22) {
                        kepala
                        pemilihLevel
                        daftarPermainan
                    }
                    .padding(22)
                }
            }
            .navigationDestination(item: $tujuan) { tujuan in
                switch tujuan {
                case .pairs:
                    PairsView(level: level)
                case .shop:
                    ShopView(level: level)
                case .cakes:
                    CakesView(level: level)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        suara.mute.toggle()
                        Haptics.tap()
                        if !suara.mute { suara.tap() }
                    } label: {
                        Image(systemName: suara.mute ? "speaker.slash.fill" : "speaker.wave.2.fill")
                            .font(.title3.bold())
                    }
                    .accessibilityLabel(suara.mute ? "Nyalakan suara" : "Matikan suara")
                }
            }
        }
    }

    /// Judul game dengan tiga blob maskot.
    private var kepala: some View {
        VStack(spacing: 8) {
            HStack(spacing: -18) {
                BlobCharacter(warna: Theme.pink, ekspresi: .senang, aksesori: .pita, ukuran: 104)
                BlobCharacter(warna: Theme.kuning, ekspresi: .senang, aksesori: .topiKoki, ukuran: 124)
                BlobCharacter(warna: Theme.biruMuda, ekspresi: .senang, aksesori: .kacamata, ukuran: 104)
            }
            Text("Zee Place")
                .font(.system(size: 46, weight: .black, design: .rounded))
                .foregroundStyle(Theme.ungu)
            Text("Rumah bermain penuh warna!")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 10)
    }

    /// Pilihan level sebelum mulai bermain.
    private var pemilihLevel: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Pilih Level")
                .font(.headline.bold())
            HStack(spacing: 10) {
                ForEach(Level.allCases) { pilihan in
                    Button {
                        level = pilihan
                        Haptics.tap()
                        SoundManager.shared.tap()
                    } label: {
                        VStack(spacing: 5) {
                            Image(systemName: pilihan.ikon)
                                .font(.title3.bold())
                            Text(pilihan.rawValue)
                                .font(.footnote.bold())
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(level == pilihan ? Theme.ungu : Color.white.opacity(0.75))
                        )
                        .foregroundStyle(level == pilihan ? Color.white : Color.primary)
                    }
                    .buttonStyle(.plain)
                    .scaleEffect(level == pilihan ? 1.04 : 1)
                    .animation(.spring(response: 0.35, dampingFraction: 0.65), value: level)
                }
            }
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    /// Tiga tombol mini-game.
    private var daftarPermainan: some View {
        VStack(spacing: 16) {
            BigButton(judul: "Purble Pairs", ikon: "rectangle.on.rectangle.angled.fill", warna: Theme.pink) {
                tujuan = .pairs
            }
            BigButton(judul: "Purble Shop", ikon: "bag.fill", warna: Theme.biruMuda) {
                tujuan = .shop
            }
            BigButton(judul: "Comfy Cakes", ikon: "birthday.cake.fill", warna: Theme.oranye) {
                tujuan = .cakes
            }
        }
    }
}

#Preview {
    MainMenuView()
}
