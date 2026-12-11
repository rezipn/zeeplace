import SwiftUI

/// Hujan confetti warna-warni untuk layar menang.
/// Digambar dengan bentuk SwiftUI, tanpa aset gambar.
struct ConfettiView: View {
    @State private var jatuh = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<60, id: \.self) { i in
                    KepingConfetti(indeks: i, jatuh: jatuh, ukuranLayar: geo.size)
                }
            }
        }
        .allowsHitTesting(false)
        .onAppear { jatuh = true }
    }
}

/// Satu keping confetti; dipisah agar compiler cepat memeriksa tipenya.
private struct KepingConfetti: View {
    let indeks: Int
    let jatuh: Bool
    let ukuranLayar: CGSize

    private var warna: Color {
        let daftar: [Color] = [Theme.pink, Theme.kuning, Theme.mint, Theme.biruMuda, Theme.oranye, Theme.ungu]
        return daftar[indeks % daftar.count]
    }

    private var lebar: CGFloat { CGFloat(7 + (indeks % 4) * 3) }
    private var tinggi: CGFloat { CGFloat(10 + (indeks % 3) * 5) }
    private var posisiX: CGFloat { ukuranLayar.width * CGFloat((indeks * 37) % 100) / 100 }
    private var posisiY: CGFloat { jatuh ? ukuranLayar.height + 30 : -30 }
    private var putaran: Double { jatuh ? Double(360 + (indeks % 5) * 90) : 0 }
    private var durasi: Double { 2.2 + Double(indeks % 7) * 0.28 }
    private var tunda: Double { Double(indeks % 10) * 0.09 }

    var body: some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(warna)
            .frame(width: lebar, height: tinggi)
            .position(x: posisiX, y: posisiY)
            .rotationEffect(.degrees(putaran))
            .animation(.easeIn(duration: durasi).delay(tunda), value: jatuh)
    }
}
