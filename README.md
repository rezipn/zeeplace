# 🏠 Zee Place

Game iOS bergaya rumah bermain dengan tiga mini-game seru untuk anak dan keluarga:

- **🃏 Purble Pairs** — permainan memory: balik kartu dan temukan semua pasangan.
- **👒 Purble Shop** — tebak pola rahasia ala Mastermind dari petunjuk titik.
- **🎂 Comfy Cakes** — rakit kue sesuai pesanan pelanggan di ban berjalan:
  pilih loyang, isi adonan, panggang (jangan gosong!), beri icing dan topping.

Semua karakter dan grafis **digambar dengan kode SwiftUI** (Shape, Path, Circle, Ellipse)
dan SF Symbols — tanpa aset gambar eksternal, tanpa library pihak ketiga, dan orisinal
(tidak meniru karakter, grafis, atau suara milik pihak lain).

## Fitur

- 3 level kesulitan per mini-game: Beginner, Intermediate, Advanced
- Karakter blob orisinal dengan 3 ekspresi, animasi kedip dan goyang,
  aksesori khas per mini-game (pita, kacamata, topi koki)
- Animasi flip 3D, hujan confetti saat menang, tombol besar yang membal saat ditekan
- Haptic feedback dan efek suara system sound, dengan tombol mute
- Skor tertinggi per level tersimpan dengan `@AppStorage` (UserDefaults)
- Mendukung Dark Mode dan berbagai ukuran iPhone (layout adaptif)

## Screenshot

> Placeholder — tambahkan screenshot di sini, misalnya `docs/menu.png`, `docs/pairs.png`.

| Menu Utama | Purble Pairs | Purble Shop | Comfy Cakes |
|---|---|---|---|
| _placeholder_ | _placeholder_ | _placeholder_ | _placeholder_ |

## Cara Build di Xcode

1. Buka `ZeePlace.xcodeproj` dengan Xcode 15 atau lebih baru.
2. Pilih target **ZeePlace** dan simulator iPhone (iOS 17+), atau iPhone fisik.
3. Untuk perangkat fisik: di tab **Signing & Capabilities**, pilih Team kamu
   (bundle identifier bawaan: `id.zeeplace.app`, ganti bila perlu).
4. Tekan **⌘R** untuk build dan menjalankan.

Tidak ada dependensi yang perlu diunduh. Target: iPhone saja, orientasi portrait,
Swift 5.9+, iOS 17+.

## Struktur Folder

```
ZeePlace/
├── ZeePlace.xcodeproj
├── README.md
├── LICENSE
└── ZeePlace/
    ├── App/                  # entry point & menu utama
    ├── Shared/               # tema, karakter blob, tombol, haptic, suara, confetti
    ├── PurblePairs/          # Model, ViewModel, View
    ├── PurbleShop/           # Model, ViewModel, View
    ├── ComfyCakes/           # Model, ViewModel, View
    └── Assets.xcassets/      # ikon aplikasi
```

Arsitektur MVVM sederhana: tiap mini-game punya Model, ViewModel (`ObservableObject`),
dan View sendiri. Komentar kode dalam bahasa Indonesia.

## Lisensi

MIT — lihat berkas [LICENSE](LICENSE).
