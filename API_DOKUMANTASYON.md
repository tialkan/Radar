# İller Arası Radar - API Dokümantasyonu

## 📡 Kaynak
**T.C. İçişleri Bakanlığı** - İller Arası Radar ve Kontrol Noktası Uygulama Sayıları
- Web: https://www.icisleri.gov.tr/iller-arasi-radar-ve-kontrol-noktasi-uygulama-sayilari
- Base URL: `https://www.icisleri.gov.tr`
- Auth: Gerekmiyor (Public API)
- Veri Güncelleme: 30 dakikada bir

---

## 🔌 API Endpoints

### 1. İlleri Getir (GetCities)

```
GET /ISAYWebPart/PolGenControlPointV2/GetCities
```

**Parametre:** Yok

**Yanıt:**
```json
[
  { "Id": 1, "Name": "Adana" },
  { "Id": 2, "Name": "Adıyaman" },
  { "Id": 3, "Name": "Afyonkarahisar" },
  { "Id": 4, "Name": "Ağrı" },
  { "Id": 68, "Name": "Aksaray" },
  ...
  // 81 il
]
```

**Not:** Id değerleri plaka kodu ile aynı DEĞİLDİR. Bakanlığın kendi sıralama sistemi vardır.

---

### 2. İlçeleri Getir (GetDistricts)

```
GET /ISAYWebPart/PolGenControlPointV2/GetDistricts?cityId={cityId}
```

**Parametre:**
| Alan | Tip | Zorunlu | Açıklama |
|------|-----|---------|----------|
| cityId | Int | Evet | GetCities'den gelen il Id'si |

**Yanıt:**
```json
[
  {
    "Id": 1872,
    "Name": "Akyurt",
    "Latitude": 40.131323,
    "Longitude": 33.08296
  },
  {
    "Id": 1130,
    "Name": "Altındağ",
    "Latitude": 39.941975,
    "Longitude": 32.854407
  },
  ...
]
```

**Veri Alanları:**
| Alan | Tip | Açıklama |
|------|-----|----------|
| Id | Int | İlçe benzersiz kimliği |
| Name | String | İlçe adı |
| Latitude | Double | İlçe enlem koordinatı |
| Longitude | Double | İlçe boylam koordinatı |

---

### 3. Rota Oluştur (CreateRoute)

```
POST /ISAYWebPart/PolGenControlPointV2/CreateRoute
```

**Content-Type:** `application/x-www-form-urlencoded`

**Parametreler:**
| Alan | Tip | Zorunlu | Açıklama |
|------|-----|---------|----------|
| fromLatitude | String | Evet | Başlangıç enlem (ilçe latitude) |
| fromLongitude | String | Evet | Başlangıç boylam (ilçe longitude) |
| toLatitude | String | Evet | Varış enlem (ilçe latitude) |
| toLongitude | String | Evet | Varış boylam (ilçe longitude) |
| fromDistrictId | Int | Evet | Başlangıç ilçe Id'si |
| toDistrictId | Int | Evet | Varış ilçe Id'si |

**Başarılı Yanıt:**
```json
{
  "success": true,
  "message": "",
  "data": {
    "FromDistrict": "Ankara, Çankaya",
    "ToDistrict": "İstanbul, Kadıköy",
    "RadarCount": 1,
    "ControlPointCount": 35,
    "CorridorCount": 0,
    "Cities": [
      {
        "City": "Ankara",
        "Radarli": 1,
        "Radarsiz": 12
      },
      {
        "City": "Bolu",
        "Radarli": 0,
        "Radarsiz": 6
      }
    ],
    "Radars": [
      {
        "id": 1234,
        "code": "1",
        "name": "Radar Adı",
        "provinceName": "ANKARA",
        "provinceCode": 6,
        "districtName": "ÇANKAYA",
        "districtCode": null,
        "activity": 3,
        "owner": 2,
        "speedLimit": 82,
        "vehicleType": 1,
        "direction": null,
        "length": null,
        "x": 32.855283,
        "y": 39.885241,
        "wkt": null
      }
    ],
    "SpeedTunnels": [
      {
        "id": 1225,
        "code": "1",
        "name": "Afyonkarahisar Merkez- Afyonkarahisar Çay",
        "provinceName": "AFYONKARAHİSAR",
        "provinceCode": 3,
        "districtName": "ÇAY",
        "districtCode": null,
        "activity": 3,
        "owner": 1,
        "speedLimit": 110,
        "vehicleType": 1,
        "direction": null,
        "length": 36,
        "startLonX": 30.608753,
        "startLatY": 38.714185,
        "endLonX": 30.974876,
        "endLatY": 38.592387,
        "wkt": null,
        "coordinates": [
          { "x": 30.974760, "y": 38.592371 },
          { "x": 30.968696, "y": 38.590319 }
        ]
      }
    ],
    "Coordinates": [
      { "x": 32.855283, "y": 39.885241 },
      { "x": 32.855259, "y": 39.885246 }
    ]
  }
}
```

---

## 📊 Veri Modelleri (Detaylı)

### RouteResponse
| Alan | Tip | Açıklama |
|------|-----|----------|
| success | Bool | İşlem başarılı mı |
| message | String | Hata mesajı (başarısızlıkta) |
| data | RouteData? | Rota verileri |

### RouteData
| Alan | Tip | Açıklama |
|------|-----|----------|
| FromDistrict | String | Başlangıç "İl, İlçe" formatında |
| ToDistrict | String | Varış "İl, İlçe" formatında |
| RadarCount | Int | Güzergahtaki toplam radar sayısı |
| ControlPointCount | Int | Toplam kontrol noktası sayısı |
| CorridorCount | Int | Hız koridoru sayısı |
| Cities | [CityStats] | Güzergah üzerindeki şehir istatistikleri |
| Radars | [Radar] | Radar noktalarının detayları |
| SpeedTunnels | [SpeedTunnel] | Hız koridorlarının detayları |
| Coordinates | [Coordinate] | Rota çizgisi koordinatları (polyline) |

### CityStats
| Alan | Tip | Açıklama |
|------|-----|----------|
| City | String | Şehir adı |
| Radarli | Int | Radarlı trafik uygulaması sayısı |
| Radarsiz | Int | Radarsız trafik uygulaması sayısı |

### Radar
| Alan | Tip | Açıklama |
|------|-----|----------|
| id | Int | Radar benzersiz kimliği |
| code | String | Radar kodu |
| name | String | Radar tanımlayıcı adı |
| provinceName | String | İl adı (BÜYÜK HARF) |
| provinceCode | Int | İl kodu |
| districtName | String | İlçe adı (BÜYÜK HARF) |
| activity | Int | Durum: 3 = Aktif |
| owner | Int | Sahip: 2 = EGM (Emniyet) |
| speedLimit | Int | Hız limiti (km/h) |
| vehicleType | Int | Araç tipi: 1 = Tüm araçlar |
| x | Double | Boylam (longitude) |
| y | Double | Enlem (latitude) |

### SpeedTunnel (Hız Koridoru)
| Alan | Tip | Açıklama |
|------|-----|----------|
| id | Int | Koridor benzersiz kimliği |
| code | String | Koridor kodu |
| name | String | Koridor adı (örn: "Ankara Merkez- Bolu Merkez") |
| provinceName | String | İl adı (BÜYÜK HARF) |
| provinceCode | Int | İl kodu |
| districtName | String | İlçe adı (BÜYÜK HARF) |
| activity | Int | Durum: 3 = Aktif |
| owner | Int | Sahip: 1 = Jandarma |
| speedLimit | Int | Hız limiti (km/h) |
| vehicleType | Int | Araç tipi: 1 = Tüm araçlar |
| length | Int | Koridor uzunluğu (km) |
| startLonX | Double | Başlangıç boylamı |
| startLatY | Double | Başlangıç enlemi |
| endLonX | Double | Bitiş boylamı |
| endLatY | Double | Bitiş enlemi |
| coordinates | [Coordinate] | Koridor çizgisi koordinatları |

### Coordinate
| Alan | Tip | Açıklama |
|------|-----|----------|
| x | Double | Boylam (longitude) |
| y | Double | Enlem (latitude) |

---

## ⚠️ Önemli Notlar

1. **activity filtresi:** Sadece `activity === 3` olan kayıtlar aktiftir, diğerleri gösterilmez
2. **owner filtresi:** Radarlar için `owner === 2` (EGM) olan kayıtlar gösterilir
3. **Koordinat sırası:** API'den `x = longitude, y = latitude` olarak gelir — MapKit'te `CLLocationCoordinate2D(latitude: y, longitude: x)` şeklinde kullanılmalı
4. **Veri yenileme:** Site "30 dakikada bir güncellenmektedir" diyor
5. **Hız koridoru:** Başlangıç-bitiş noktaları arasında ortalama hız ölçümü yapan sistemler
6. **Radarlı vs Radarsız:** 
   - Radarlı = Sabit radar cihazı ile denetim
   - Radarsız = Kontrol noktasında görevli personel ile denetim

---

## 🗺️ Harita Gösterimi

### Rota Çizimi
- **Rota:** Mavi düz çizgi (`Coordinates` dizisi ile polyline)
- **Hız Koridoru:** Kırmızı kesik çizgi (her SpeedTunnel'ın `coordinates` dizisi)
- **Radar İkonu:** Kırmızı kamera ikonu (her Radar'ın x,y koordinatı)
- **Hız Koridoru İkonu:** Mavi ikon (başlangıç ve bitiş noktaları)

### İkon Kaynakları (orijinal sitedeki)
- Radar: `/Areas/WebPart/Contents/PolGenControlPointV2/images/SpeedCam.png`
- Kontrol Noktası: `/Areas/WebPart/Contents/PolGenControlPointV2/images/SerbestYol.png`
- Hız Koridoru: `/Areas/WebPart/Contents/PolGenControlPointV2/images/HizKoridoru.png`

---

## 📱 Örnek API Çağrısı (Swift)

```swift
// 1. İlleri getir
let citiesURL = URL(string: "https://www.icisleri.gov.tr/ISAYWebPart/PolGenControlPointV2/GetCities")!

// 2. İlçeleri getir (Ankara = cityId: 6)
let districtsURL = URL(string: "https://www.icisleri.gov.tr/ISAYWebPart/PolGenControlPointV2/GetDistricts?cityId=6")!

// 3. Rota oluştur
var request = URLRequest(url: URL(string: "https://www.icisleri.gov.tr/ISAYWebPart/PolGenControlPointV2/CreateRoute")!)
request.httpMethod = "POST"
request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
let body = "fromLatitude=39.925533&fromLongitude=32.866287&toLatitude=41.008238&toLongitude=28.978359&fromDistrictId=1131&toDistrictId=1186"
request.httpBody = body.data(using: .utf8)
```

---

## 📋 Bilinen İl Id Örnekleri

| İl | API Id |
|----|--------|
| Adana | 1 |
| Adıyaman | 2 |
| Afyonkarahisar | 3 |
| Ağrı | 4 |
| Aksaray | 68 |
| Ankara | 6 |
| İstanbul | 34 |
| İzmir | 35 |
| Antalya | 7 |
| Bursa | 16 |

> Not: Tam liste için GetCities endpoint'ini çağırın.
