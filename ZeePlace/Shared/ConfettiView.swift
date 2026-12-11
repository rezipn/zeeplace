import SwiftUI

/// Hujan confetti warna-warni untuk layar menang.
/// Digambar dengan bentuk SwiftUI, tanpa aset gambar.
struct ConfettiView: View {
    @State private var jatuh = false

    private let warna: [Color] = [Theme.pink, Theme.kuning, Theme.mint, Theme.biruMuda, Theme.oranye, Theme.ungu]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<60, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(warna[i % warna.count])
                        .frame(width: CGFloat(7 + (i % 4) * 3), height: CGFloat(10 + (i % 3) * 5))
                        .position(
                            x: geo.size.width * CGFloat((i * 37) % 100) / 100,
                            y: jatuh ? geo.size.height + 30 : -30
                        )
                        .rotationEffect(.degrees(jatuh ? Double(360 + (i % 5) * 90) : 0))
                        .animation(
                            .easeIn(duration: 2.2 + Double(i % 7) * 0.28)
                                .delay(Double(i % 10) * 0.09),
                            value: jatuh
                        )
                }
            }
        }
        .allowsHitTesting(false)
        .onAppear { jatuh = true }
    }
}
