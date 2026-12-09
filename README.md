# Harfhane – Android başlangıç projesi

Bu proje Flutter ile hazırlanır. Android telefon ve tablet hedeflenir.

## Bu sürümde
- Lacivert-altın ana menü ve oyuncu adı
- 10 turluk tek cihaz oyun akışı
- İlk 5 tur 5 harf, sonraki 5 tur 6 harf
- Tur başına 30 saniye ve en fazla 8 tahmin
- Yeşil / turuncu / gri harf geri bildirimi (tekrarlı harfler doğru sayılır)
- Aynı maçta cevap kelimesinin tekrar seçilmemesi
- Tur puanlaması, 3 saniyelik tur özeti ve final puan tablosu

## Henüz eklenmeyenler
Bu sürüm çevrim içi çok oyunculu değildir. Oda kurma/şifre, takım sırası, sohbet, gerçek müzik ve efekt sesleri, kalıcı ayarlar ve 200+200 kelimelik son sözlük henüz tamamlanmadı. İçerideki kelime listeleri oyun motorunu test etmek için örnektir.

## APK oluşturma
GitHub deposuna proje dosyalarını yükledikten sonra Actions sekmesinden **Android APK** iş akışını çalıştır. Başarılı işlemde `harfhane-apk` adlı artifact içinden `app-release.apk` indirilebilir.

Yerel Flutter ortamında:
```bash
flutter pub get
flutter run
flutter build apk --release
```
APK yolu: `build/app/outputs/flutter-apk/app-release.apk`
