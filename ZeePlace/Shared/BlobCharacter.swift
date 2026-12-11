import SwiftUI

/// Ekspresi wajah karakter blob.
enum Ekspresi {
    case senang
    case netral
    case sedih
}

/// Aksesori khas tiap mini-game.
enum Aksesori {
    case topiKoki   // Comfy Cakes
    case kacamata   // Purble Shop
    case pita       // Purble Pairs
    case tidakAda
}

/// Karakter blob orisinal yang digambar sepenuhnya dengan kode SwiftUI.
/// Punya mata besar, pipi merona, animasi kedip, dan goyang halus.
struct BlobCharacter: View {
    var warna: Color = Theme.mint
    var ekspresi: Ekspresi = .senang
    var aksesori: Aksesori = .tidakAda
    var ukuran: CGFloat = 150

    @State private var kedip = false
    @State private var goyang = false

    var body: some View {
        ZStack {
            // Badan blob: elips membulat dengan perut lebih terang
            Ellipse()
                .fill(warna.gradient)
                .frame(width: ukuran, height: ukuran * 0.92)
                .shadow(color: warna.opacity(0.45), radius: 16, y: 10)
            Ellipse()
                .fill(Color.white.opacity(0.35))
                .frame(width: ukuran * 0.58, height: ukuran * 0.5)
                .offset(y: ukuran * 0.16)

            // Pipi merona
            HStack(spacing: ukuran * 0.52) {
                Circle().fill(Theme.pink.opacity(0.75))
                Circle().fill(Theme.pink.opacity(0.75))
            }
            .frame(width: ukuran * 0.2, height: ukuran * 0.13)
            .offset(y: ukuran * 0.08)

            // Mata besar yang berkedip
            HStack(spacing: ukuran * 0.24) {
                mata
                mata
            }
            .offset(y: -ukuran * 0.1)

            // Mulut sesuai ekspresi
            mulut
                .offset(y: ukuran * 0.14)

            // Aksesori di atas kepala / wajah
            aksesoriView
        }
        .frame(width: ukuran, height: ukuran)
        .rotationEffect(.degrees(goyang ? 2.2 : -2.2), anchor: .bottom)
        .offset(y: goyang ? -4 : 2)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                goyang = true
            }
            mulaiKedip()
        }
    }

    /// Satu mata: putih, pupil, dan kilau; menutup saat kedip.
    private var mata: some View {
        ZStack {
            Ellipse()
                .fill(Color.white)
                .frame(width: ukuran * 0.2, height: kedip ? ukuran * 0.03 : ukuran * 0.26)
            if !kedip {
                Circle()
                    .fill(Color.black.opacity(0.85))
                    .frame(width: ukuran * 0.1, height: ukuran * 0.1)
                    .offset(y: ukuran * 0.02)
                Circle()
                    .fill(Color.white)
                    .frame(width: ukuran * 0.035, height: ukuran * 0.035)
                    .offset(x: ukuran * 0.03, y: -ukuran * 0.02)
            }
        }
        .animation(.easeInOut(duration: 0.12), value: kedip)
    }

    /// Mulut digambar dengan Path: senyum, datar, atau cemberut.
    private var mulut: some View {
        Path { path in
            let lebar = ukuran * 0.22
            let tinggi = ukuran * 0.12
            path.move(to: CGPoint(x: -lebar / 2, y: 0))
            switch ekspresi {
            case .senang:
                path.addQuadCurve(
                    to: CGPoint(x: lebar / 2, y: 0),
                    control: CGPoint(x: 0, y: tinggi)
                )
            case .netral:
                path.addLine(to: CGPoint(x: lebar / 2, y: 0))
            case .sedih:
                path.addQuadCurve(
                    to: CGPoint(x: lebar / 2, y: 0),
                    control: CGPoint(x: 0, y: -tinggi)
                )
            }
        }
        .stroke(Color.black.opacity(0.75), style: StrokeStyle(lineWidth: ukuran * 0.035, lineCap: .round))
        .frame(width: ukuran * 0.3, height: ukuran * 0.16)
    }

    @ViewBuilder
    private var aksesoriView: some View {
        switch aksesori {
        case .topiKoki:
            VStack(spacing: -ukuran * 0.04) {
                HStack(spacing: -ukuran * 0.08) {
                    Circle().fill(Color.white)
                    Circle().fill(Color.white)
                    Circle().fill(Color.white)
                }
                .frame(width: ukuran * 0.34, height: ukuran * 0.24)
                RoundedRectangle(cornerRadius: ukuran * 0.05)
                    .fill(Color.white)
                    .frame(width: ukuran * 0.44, height: ukuran * 0.16)
                    .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
            }
            .offset(y: -ukuran * 0.52)
        case .kacamata:
            HStack(spacing: ukuran * 0.06) {
                Circle().stroke(Theme.oranye, lineWidth: ukuran * 0.045)
                Circle().stroke(Theme.oranye, lineWidth: ukuran * 0.045)
            }
            .frame(width: ukuran * 0.3, height: ukuran * 0.3)
            .offset(y: -ukuran * 0.1)
        case .pita:
            HStack(spacing: -ukuran * 0.03) {
                Ellipse().fill(Theme.pink)
                    .frame(width: ukuran * 0.24, height: ukuran * 0.16)
                    .rotationEffect(.degrees(-24))
                Circle().fill(Theme.oranye)
                    .frame(width: ukuran * 0.11, height: ukuran * 0.11)
                Ellipse().fill(Theme.pink)
                    .frame(width: ukuran * 0.24, height: ukuran * 0.16)
                    .rotationEffect(.degrees(24))
            }
            .offset(x: ukuran * 0.3, y: -ukuran * 0.46)
        case .tidakAda:
            EmptyView()
        }
    }

    /// Kedip acak setiap 2,4-4 detik.
    private func mulaiKedip() {
        DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 2.4...4.0)) {
            kedip = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
                kedip = false
                mulaiKedip()
            }
        }
    }
}

#Preview {
    HStack {
        BlobCharacter(warna: Theme.mint, ekspresi: .senang, aksesori: .pita)
        BlobCharacter(warna: Theme.kuning, ekspresi: .netral, aksesori: .topiKoki)
        BlobCharacter(warna: Theme.biruMuda, ekspresi: .sedih, aksesori: .kacamata)
    }
    .padding()
}
