import SwiftUI

/// Layar permainan Comfy Cakes.
struct CakesView: View {
    @StateObject private var vm: CakesViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var banBergerak = false

    init(level: Level) {
        _vm = StateObject(wrappedValue: CakesViewModel(level: level))
    }

    var body: some View {
        ZStack {
            Theme.latar.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 18) {
                    kepala
                    kartuPesanan
                    banBerjalan
                    panelLangkah
                }
                .padding()
            }

            if vm.menang { layarHasil(menang: true) }
            if vm.menang { ConfettiView() }
            if vm.kalah { layarHasil(menang: false) }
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
        .onAppear {
            withAnimation(.linear(duration: vm.config.kecepatanBan).repeatForever(autoreverses: false)) {
                banBergerak = true
            }
        }
    }

    /// Kepala layar: blob koki, skor, target, kesalahan, dan timer.
    private var kepala: some View {
        HStack(spacing: 14) {
            BlobCharacter(warna: Theme.kuning, ekspresi: vm.ekspresiBlob, aksesori: .topiKoki, ukuran: 86)
            VStack(alignment: .leading, spacing: 6) {
                Text("Comfy Cakes")
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                Text(vm.level.rawValue)
                    .font(.subheadline.bold())
                    .foregroundStyle(.secondary)
                HStack(spacing: 10) {
                    Label("\(vm.skor)", systemImage: "star.fill")
                    Label("\(vm.kueBenar)/\(vm.config.targetKue) kue", systemImage: "birthday.cake.fill")
                    Label("\(vm.kesalahan)/\(vm.config.maksSalah)", systemImage: "xmark.circle.fill")
                        .foregroundStyle(vm.kesalahan >= vm.config.maksSalah - 1 ? .red : .primary)
                    if let sisa = vm.sisaWaktu {
                        Label(formatWaktu(sisa), systemImage: "timer")
                            .foregroundStyle(sisa <= 20 ? .red : .primary)
                    }
                }
                .font(.footnote.bold())
            }
            Spacer()
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
    }

    /// Kartu pesanan pelanggan.
    private var kartuPesanan: some View {
        HStack(spacing: 14) {
            Image(systemName: "person.crop.circle.badge.checkmark")
                .font(.system(size: 40))
                .foregroundStyle(Theme.oranye)
            VStack(alignment: .leading, spacing: 4) {
                Text("Pesanan pelanggan")
                    .font(.headline.bold())
                Text(vm.pesanan.deskripsi)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(16)
        .background(Color.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(Theme.oranye.opacity(0.55), style: StrokeStyle(lineWidth: 2, dash: [7, 5]))
        }
    }

    /// Ban berjalan dengan kue yang sedang dirakit di atasnya.
    private var banBerjalan: some View {
        VStack(spacing: 12) {
            ZStack {
                // Permukaan ban dengan garis-garis bergerak.
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color(red: 0.36, green: 0.38, blue: 0.44))
                    .frame(height: 170)
                    .overlay {
                        HStack(spacing: 26) {
                            ForEach(0..<14, id: \.self) { _ in
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.white.opacity(0.28))
                                    .frame(width: 10, height: 150)
                            }
                        }
                        .offset(x: banBergerak ? 36 : 0)
                        .clipped()
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                kueView
                    .offset(y: -6)
            }

            if vm.tahap == .memanggang {
                meterOven
            }

            if !vm.pesanTerakhir.isEmpty {
                Text(vm.pesanTerakhir)
                    .font(.subheadline.bold())
                    .multilineTextAlignment(.center)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: vm.pesanTerakhir)
    }

    /// Gambar kue yang sedang dirakit, digambar dengan bentuk SwiftUI.
    private var kueView: some View {
        VStack(spacing: -8) {
            if let topping = vm.toppingDipilih {
                Image(systemName: topping.ikon)
                    .font(.system(size: 42, weight: .bold))
                    .foregroundStyle(topping.warna)
                    .shadow(color: .black.opacity(0.2), radius: 4, y: 3)
                    .transition(.scale.combined(with: .opacity))
                    .zIndex(3)
            }
            if let icing = vm.icingDipilih {
                Capsule()
                    .fill(icing.warna.gradient)
                    .frame(width: 150, height: 34)
                    .shadow(color: .black.opacity(0.12), radius: 4, y: 3)
                    .transition(.scale.combined(with: .opacity))
                    .zIndex(2)
            }
            if let bentuk = vm.bentukDipilih {
                ZStack {
                    bentukKue(bentuk)
                        .fill((vm.rasaDipilih?.warna ?? Color.gray.opacity(0.35)).gradient)
                        .frame(width: 180, height: 92)
                        .shadow(color: .black.opacity(0.2), radius: 8, y: 6)
                    if vm.rasaDipilih == nil {
                        Text("loyang kosong")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                    }
                }
                .transition(.scale.combined(with: .opacity))
            } else {
                VStack(spacing: 6) {
                    Image(systemName: "tray.fill")
                        .font(.system(size: 52))
                        .foregroundStyle(.white.opacity(0.85))
                    Text("Pilih loyang untuk mulai")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                }
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.65), value: vm.bentukDipilih)
        .animation(.spring(response: 0.45, dampingFraction: 0.65), value: vm.rasaDipilih)
        .animation(.spring(response: 0.45, dampingFraction: 0.65), value: vm.icingDipilih)
        .animation(.spring(response: 0.45, dampingFraction: 0.65), value: vm.toppingDipilih)
    }

    /// Bentuk dasar kue sesuai loyang.
    @ViewBuilder
    private func bentukKue(_ bentuk: BentukKue) -> some Shape {
        switch bentuk {
        case .bulat:
            return AnyShape(RoundedRectangle(cornerRadius: 46, style: .continuous))
        case .kotak:
            return AnyShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        case .hati:
            return AnyShape(RoundedRectangle(cornerRadius: 60, style: .continuous))
        }
    }

    /// Meter oven dengan zona matang sempurna berwarna hijau.
    private var meterOven: some View {
        VStack(spacing: 8) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.black.opacity(0.12))
                    // Zona matang sempurna 0,55...0,85
                    Capsule()
                        .fill(Theme.mint)
                        .frame(width: geo.size.width * 0.30)
                        .offset(x: geo.size.width * 0.55)
                    Capsule()
                        .fill(vm.kemajuanOven > 1.0 ? Color.red : Theme.oranye)
                        .frame(width: max(10, geo.size.width * min(vm.kemajuanOven, 1.0)))
                }
            }
            .frame(height: 20)
            HStack {
                Text("mentah").font(.caption.bold()).foregroundStyle(.secondary)
                Spacer()
                Text("matang sempurna").font(.caption.bold()).foregroundStyle(.green)
                Spacer()
                Text("gosong").font(.caption.bold()).foregroundStyle(.red)
            }
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    /// Panel pilihan sesuai tahapan pembuatan saat ini.
    private var panelLangkah: some View {
        VStack(spacing: 14) {
            switch vm.tahap {
            case .pilihLoyang:
                judulLangkah("1. Pilih loyang")
                barisPilihan(vm.bentukTersedia) { bentuk in
                    pilihanIkon(ikon: bentuk.ikon, nama: bentuk.rawValue, warna: Theme.oranye) {
                        vm.pilihLoyang(bentuk)
                    }
                }
            case .isiAdonan:
                judulLangkah("2. Isi adonan")
                barisPilihan(vm.rasaTersedia) { rasa in
                    pilihanWarna(nama: rasa.rawValue, warna: rasa.warna) {
                        vm.isiAdonan(rasa)
                    }
                }
            case .memanggang:
                judulLangkah("3. Panggang di oven")
                if vm.kemajuanOven == 0 {
                    BigButton(judul: "Masukkan ke Oven", ikon: "flame.fill", warna: Theme.oranye) {
                        vm.masukOven()
                    }
                } else {
                    BigButton(judul: "Keluarkan dari Oven", ikon: "hand.raised.fill", warna: Theme.pink) {
                        vm.keluarOven()
                    }
                }
            case .beriIcing:
                judulLangkah("4. Beri icing")
                barisPilihan(vm.icingTersedia) { icing in
                    pilihanWarna(nama: icing.rawValue, warna: icing.warna) {
                        vm.beriIcing(icing)
                    }
                }
            case .beriTopping:
                judulLangkah("5. Beri topping")
                barisPilihan(vm.toppingTersedia) { topping in
                    pilihanIkon(ikon: topping.ikon, nama: topping.rawValue, warna: topping.warna) {
                        vm.beriTopping(topping)
                    }
                }
            case .siapSaji:
                judulLangkah("Kue siap!")
                BigButton(judul: "Sajikan ke Pelanggan", ikon: "checkmark.circle.fill", warna: Theme.mint) {
                    vm.sajikan()
                }
            }

            if vm.tahap != .pilihLoyang {
                Button(role: .destructive) {
                    vm.buangKue()
                } label: {
                    Label("Buang ke Tempat Sampah", systemImage: "trash.fill")
                        .font(.headline.bold())
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .animation(.easeInOut(duration: 0.3), value: vm.tahap)
    }

    private func judulLangkah(_ teks: String) -> some View {
        Text(teks)
            .font(.headline.bold())
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Baris pilihan horizontal yang bisa digeser.
    private func barisPilihan<T: Identifiable, Konten: View>(
        _ items: [T],
        @ViewBuilder konten: @escaping (T) -> Konten
    ) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(items) { item in
                    konten(item)
                }
            }
            .padding(.vertical, 4)
        }
    }

    private func pilihanIkon(ikon: String, nama: String, warna: Color, aksi: @escaping () -> Void) -> some View {
        Button(action: aksi) {
            VStack(spacing: 7) {
                Image(systemName: ikon)
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(warna)
                Text(nama)
                    .font(.caption.bold())
                    .foregroundStyle(.primary)
            }
            .frame(width: 92, height: 92)
            .background(Color.white.opacity(0.8), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: .black.opacity(0.1), radius: 6, y: 4)
        }
        .buttonStyle(.plain)
    }

    private func pilihanWarna(nama: String, warna: Color, aksi: @escaping () -> Void) -> some View {
        Button(action: aksi) {
            VStack(spacing: 7) {
                Circle()
                    .fill(warna.gradient)
                    .frame(width: 46, height: 46)
                    .shadow(color: warna.opacity(0.5), radius: 7, y: 4)
                    .overlay {
                        Circle().stroke(Color.black.opacity(0.08), lineWidth: 1)
                    }
                Text(nama)
                    .font(.caption.bold())
                    .foregroundStyle(.primary)
            }
            .frame(width: 92, height: 92)
            .background(Color.white.opacity(0.8), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: .black.opacity(0.1), radius: 6, y: 4)
        }
        .buttonStyle(.plain)
    }

    /// Layar menang / kalah.
    private func layarHasil(menang: Bool) -> some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
            VStack(spacing: 16) {
                BlobCharacter(
                    warna: Theme.kuning,
                    ekspresi: menang ? .senang : .sedih,
                    aksesori: .topiKoki,
                    ukuran: 120
                )
                Text(menang ? "Koki Hebat! 🎉" : "Permainan Selesai")
                    .font(.system(size: 32, weight: .heavy, design: .rounded))
                    .multilineTextAlignment(.center)
                Text(menang
                     ? "Target \(vm.config.targetKue) kue tercapai!"
                     : "Kue benar: \(vm.kueBenar) dari target \(vm.config.targetKue).")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Text("Skor: \(vm.skor)")
                    .font(.title2.bold())
                Text("Skor tertinggi: \(vm.skorTertinggi)")
                    .font(.subheadline.bold())
                    .foregroundStyle(.secondary)
                BigButton(judul: "Main Lagi", ikon: "arrow.clockwise", warna: Theme.oranye) {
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
        .animation(.spring(response: 0.45, dampingFraction: 0.7), value: menang)
    }

    private func formatWaktu(_ detik: Int) -> String {
        String(format: "%d:%02d", detik / 60, detik % 60)
    }
}

#Preview {
    NavigationStack {
        CakesView(level: .beginner)
    }
}
