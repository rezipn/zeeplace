import SwiftUI

/// Layar permainan Purble Shop.
struct ShopView: View {
    @StateObject private var vm: ShopViewModel
    @Environment(\.dismiss) private var dismiss

    init(level: Level) {
        _vm = StateObject(wrappedValue: ShopViewModel(level: level))
    }

    var body: some View {
        ZStack {
            Theme.latar.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 18) {
                    kepala
                    areaTebakan
                    paletWarna
                    tombolAksi
                    riwayatView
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
    }

    /// Kepala layar: blob berkacamata dan sisa percobaan.
    private var kepala: some View {
        HStack(spacing: 14) {
            BlobCharacter(warna: Theme.biruMuda, ekspresi: vm.ekspresiBlob, aksesori: .kacamata, ukuran: 86)
            VStack(alignment: .leading, spacing: 6) {
                Text("Purble Shop")
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                Text("\(vm.level.rawValue) • \(vm.config.slot) slot • \(vm.config.jumlahWarna) warna")
                    .font(.subheadline.bold())
                    .foregroundStyle(.secondary)
                Label("Sisa percobaan: \(vm.sisaPercobaan)", systemImage: "target")
                    .font(.footnote.bold())
                    .foregroundStyle(vm.sisaPercobaan <= 2 ? .red : .primary)
            }
            Spacer()
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
    }

    /// Baris slot tebakan yang sedang disusun.
    private var areaTebakan: some View {
        VStack(spacing: 10) {
            Text("Susun tebakanmu")
                .font(.headline.bold())
            HStack(spacing: 14) {
                ForEach(0..<vm.config.slot, id: \.self) { indeks in
                    Button {
                        vm.pilihSlot(indeks)
                    } label: {
                        ZStack {
                            Circle()
                                .fill(vm.tebakan[indeks]?.warna ?? Color.white.opacity(0.7))
                                .frame(width: 58, height: 58)
                                .shadow(color: .black.opacity(0.15), radius: 6, y: 4)
                            if vm.tebakan[indeks] == nil {
                                Image(systemName: "questionmark")
                                    .font(.title3.bold())
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .overlay {
                            Circle()
                                .stroke(Theme.ungu, lineWidth: vm.slotAktif == indeks ? 4 : 0)
                                .frame(width: 68, height: 68)
                        }
                        .scaleEffect(vm.slotAktif == indeks ? 1.1 : 1)
                    }
                    .buttonStyle(.plain)
                    .animation(.spring(response: 0.35, dampingFraction: 0.6), value: vm.slotAktif)
                    .animation(.spring(response: 0.4, dampingFraction: 0.55), value: vm.tebakan[indeks])
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    /// Palet warna untuk dipilih pemain.
    private var paletWarna: some View {
        VStack(spacing: 10) {
            Text("Pilih warna")
                .font(.headline.bold())
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4),
                spacing: 12
            ) {
                ForEach(vm.palet) { warna in
                    Button {
                        vm.pilihWarna(warna)
                    } label: {
                        VStack(spacing: 5) {
                            Circle()
                                .fill(warna.warna.gradient)
                                .frame(width: 52, height: 52)
                                .shadow(color: warna.warna.opacity(0.5), radius: 8, y: 5)
                            Text(warna.nama)
                                .font(.caption.bold())
                                .foregroundStyle(.primary)
                        }
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(Color.white.opacity(0.65), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(18)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var tombolAksi: some View {
        HStack(spacing: 14) {
            Button {
                vm.hapusTebakan()
            } label: {
                Label("Hapus", systemImage: "trash.fill")
                    .font(.headline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.white.opacity(0.8), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            }
            .buttonStyle(.plain)

            Button {
                vm.cek()
            } label: {
                Label("Cek", systemImage: "checkmark.circle.fill")
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        (vm.siapCek ? Theme.biruMuda : Color.gray).gradient,
                        in: RoundedRectangle(cornerRadius: 22, style: .continuous)
                    )
            }
            .buttonStyle(.plain)
            .disabled(!vm.siapCek)
            .animation(.easeInOut(duration: 0.25), value: vm.siapCek)
        }
    }

    /// Riwayat tebakan berurutan beserta petunjuknya.
    private var riwayatView: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Riwayat Tebakan")
                .font(.headline.bold())
            if vm.riwayat.isEmpty {
                Text("Belum ada tebakan. Petunjuk akan muncul di sini.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ForEach(Array(vm.riwayat.enumerated()), id: \.element.id) { nomor, tebakan in
                HStack(spacing: 12) {
                    Text("\(nomor + 1)")
                        .font(.headline.bold())
                        .foregroundStyle(.secondary)
                        .frame(width: 26)
                    HStack(spacing: 7) {
                        ForEach(Array(tebakan.pilihan.enumerated()), id: \.offset) { _, warna in
                            Circle()
                                .fill(warna.warna.gradient)
                                .frame(width: 30, height: 30)
                                .shadow(color: .black.opacity(0.12), radius: 3, y: 2)
                        }
                    }
                    Spacer()
                    // Petunjuk: titik penuh = benar posisi, titik kosong = benar warna saja.
                    HStack(spacing: 5) {
                        ForEach(0..<tebakan.benarPosisi, id: \.self) { _ in
                            Circle().fill(Color.primary).frame(width: 13, height: 13)
                        }
                        ForEach(0..<tebakan.benarWarna, id: \.self) { _ in
                            Circle().stroke(Color.primary, lineWidth: 2).frame(width: 13, height: 13)
                        }
                    }
                    Text("\(tebakan.benarPosisi) tepat • \(tebakan.benarWarna) warna")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                }
                .padding(12)
                .background(Color.white.opacity(0.7), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .animation(.spring(response: 0.45, dampingFraction: 0.75), value: vm.riwayat.count)
    }

    /// Layar menang / kalah; kalah menampilkan pola rahasia.
    private func layarHasil(menang: Bool) -> some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
            VStack(spacing: 16) {
                BlobCharacter(
                    warna: Theme.biruMuda,
                    ekspresi: menang ? .senang : .sedih,
                    aksesori: .kacamata,
                    ukuran: 120
                )
                Text(menang ? "Ketebak! 🎉" : "Percobaan Habis")
                    .font(.system(size: 32, weight: .heavy, design: .rounded))
                if menang {
                    Text("Pola ketemu dalam \(vm.riwayat.count) percobaan.")
                        .foregroundStyle(.secondary)
                    Text("Skor: \(vm.skor)")
                        .font(.title2.bold())
                    Text("Skor tertinggi: \(vm.skorTertinggi)")
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)
                } else {
                    Text("Pola rahasianya adalah:")
                        .foregroundStyle(.secondary)
                    HStack(spacing: 10) {
                        ForEach(Array(vm.polaRahasia.enumerated()), id: \.offset) { _, warna in
                            VStack(spacing: 5) {
                                Circle()
                                    .fill(warna.warna.gradient)
                                    .frame(width: 52, height: 52)
                                    .shadow(color: .black.opacity(0.15), radius: 6, y: 4)
                                Text(warna.nama)
                                    .font(.caption.bold())
                            }
                        }
                    }
                }
                BigButton(judul: "Main Lagi", ikon: "arrow.clockwise", warna: Theme.biruMuda) {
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
}

#Preview {
    NavigationStack {
        ShopView(level: .beginner)
    }
}
