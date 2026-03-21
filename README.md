# İller Arası Radar

Türkiye genelinde şehirler arası güzergahlardaki radar noktaları, kontrol noktaları ve hız koridorlarını gösteren iOS navigasyon uygulaması.

<p align="center">
  <img src="screenshots/01_rota_sorgu.png" width="250" />
  <img src="screenshots/02_guzergah_detay.png" width="250" />
  <img src="screenshots/03_harita.png" width="250" />
</p>

## Özellikler

- **Rota Sorgulama** — Başlangıç ve varış noktasını seçin, güzergahtaki tüm denetim noktalarını görün
- **Harita Görünümü** — Rota, radar noktaları ve hız koridorları harita üzerinde işaretlenir
- **Radar Navigasyonu** — Kontrol noktalarına yaklaşırken sesli ve görüntülü uyarı
- **Hız Tespiti** — GPS ile anlık hız ölçümü, hız aşımı uyarısı
- **Sesli Uyarı** — Türkçe sesli bildirim (2 km ve 800 m mesafede)
- **Güzergah Detayı** — İl bazında radarlı/radarsız uygulama sayıları
- **Hız Koridorları** — Ortalama hız ölçüm sistemleri detayları
- **Rota Kaydetme** — Sık kullanılan güzergahları kaydedin
- **Paylaşım** — Sonuçları paylaşın

## Veri Kaynağı

[T.C. İçişleri Bakanlığı — İller Arası Radar ve Kontrol Noktası Uygulama Sayıları](https://www.icisleri.gov.tr/iller-arasi-radar-ve-kontrol-noktasi-uygulama-sayilari)

Veriler her sorguda bakanlık sunucularından anlık olarak çekilir.

## Teknoloji

- **SwiftUI** — iOS 17+
- **MapKit** — Apple Maps entegrasyonu
- **CoreLocation** — GPS konum takibi ve hız ölçümü
- **AVFoundation** — Türkçe sesli uyarı sistemi

## Kurulum

1. Repo'yu klonlayın
2. `IllerArasiRadar.xcodeproj` dosyasını Xcode ile açın
3. Team ayarını yapın (Signing & Capabilities)
4. Çalıştırın

## API

Uygulama İçişleri Bakanlığı'nın 3 API endpoint'ini kullanır:

| Endpoint | Method | Açıklama |
|----------|--------|----------|
| `/ISAYWebPart/PolGenControlPointV2/GetCities` | GET | Tüm iller |
| `/ISAYWebPart/PolGenControlPointV2/GetDistricts?cityId=` | GET | İlçeler |
| `/ISAYWebPart/PolGenControlPointV2/CreateRoute` | POST | Rota sorgulama |

Detaylı API dokümantasyonu için [API_DOKUMANTASYON.md](API_DOKUMANTASYON.md) dosyasına bakın.

## Gizlilik

Uygulama kişisel veri toplamaz. Konum verisi yalnızca cihazda işlenir, sunucuya gönderilmez. [Gizlilik Politikası](https://tialkan.github.io/Radar/)

## Lisans

MIT License
