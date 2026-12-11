import SwiftUI

/// Tombol besar yang mudah di-tap anak, dengan animasi tekan membal.
struct BigButton: View {
    let judul: String
    let ikon: String
    let warna: Color
    var aksi: () -> Void

    @State private var ditekan = false

    var body: some View {
        Button {
            Haptics.tap()
            SoundManager.shared.tap()
            aksi()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: ikon)
                    .font(.system(size: 30, weight: .bold))
                Text(judul)
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.headline.bold())
            }
            .foregroundStyle(.white)
            .padding(.vertical, 20)
            .padding(.horizontal, 22)
            .background(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(warna.gradient)
                    .shadow(color: warna.opacity(0.45), radius: 14, y: 8)
            )
            .scaleEffect(ditekan ? 0.95 : 1)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) { ditekan = true } }
                .onEnded { _ in withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) { ditekan = false } }
        )
    }
}
