# 🚗 Profesyonel FiveM Garaj Sistemi
**Mesleklere Özel & Impound Desteği | Modern UI Tasarımı**

Bu profesyonel FiveM garaj sistemi, mesleklere özel garajlar, impound sistemi ve preview özelliklerini destekleyen, kullanıcı dostu bir çözümdür.

## ✨ Yeni Özellikler

### 🚔 **Mesleklere Özel Garajlar**
- **Polis Garajı**: Polis araçları için özel garaj
- **Ambulans Garajı**: Sağlık personeli araçları
- **Tamirci Garajı**: Çekici ve servis araçları
- **Job Kontrolü**: Sadece ilgili meslek çalışanları erişebilir

### 🔒 **Impound Sistemi** 
- **Para Karşılığı Geri Alma**: Config'de `impoundMoney` true ise ücret alınır
- **Impound Bilgileri**: Sebep, polis memuru, tarih/saat
- **Otomatik Fiyatlandırma**: Araç kategorisine göre fiyat hesaplaması
- **Polis Komutları**: `/impoundvehicle [plaka] [sebep]`

### 🎥 **Gelişmiş Preview Sistemi**
- **Özel Preview Koordinatları**: Her garaj için ayrı preview alanı
- **Camera Kontrolü**: Config'de belirlenen camera pozisyonları
- **Auto-Rotate**: Otomatik dönen kamera sistemi
- **FiveM Native Entegrasyonu**: Gerçek FiveM camera sistemi

## 📁 Dosya Yapısı

```
fivem-garage/
├── fxmanifest.lua          # Resource manifest
├── config.lua              # Konfigürasyon dosyası
├── server/
│   └── server.lua          # Server-side Lua kodu
├── client/
│   └── client.lua          # Client-side Lua kodu
├── sql/
│   └── garages.sql         # Veritabanı şeması
└── web/                    # React UI (build klasörü)
    └── build/
        ├── index.html
        └── static/
```

## 🛠️ Kurulum

### 1. Gereksinimler
- **FiveM Server**
- **oxmysql** resource
- **QBCore Framework**
- **qb-target** (opsiyonel)

### 2. Script Kurulumu
```bash
# 1. fivem-garage klasörünü resources dizinine kopyalayın
cp -r fivem-garage /path/to/your/server/resources/

# 2. server.cfg dosyanızı düzenleyin
echo "ensure fivem-garage" >> server.cfg
```

### 3. Veritabanı Kurulumu
```sql
-- sql/garages.sql dosyasını çalıştırın
SOURCE path/to/fivem-garage/sql/garages.sql
```

### 4. React UI Kurulumu (Test İçin)
```bash
# Frontend klasöründe
cd /path/to/frontend
yarn install
yarn start
```

## ⚙️ Konfigürasyon

### config.lua Ayarları

```lua
-- Garaj Konumları
Config.Garages = {
    ['legion_garage'] = {
        name = 'Legion Square Garage',
        coords = vector3(215.9499, -809.698, 30.731),
        spawn = vector4(229.700, -800.1149, 30.5616, 157.87),
        camera = vector3(235.0, -805.0, 35.0),
        type = 'public',
        maxSlots = 10,
        price = 100
    }
}

-- UI Ayarları
Config.UI = {
    openKey = 38, -- E tuşu
    blurIntensity = 15,
    animationSpeed = 300,
    previewTime = 10000 -- 10 saniye
}
```

## 🎮 Kullanım

### 👮‍♂️ Polis İçin
- **Araç Spawn**: E tuşu ile polis garajını açın
- **İmpound**: `/impoundvehicle [plaka] [sebep]` komutu
- **İmpound Erişimi**: Polis impound lot'una erişim

### 🚑 Sağlık Personeli İçin  
- **Ambulans Garajı**: E tuşu ile ambulans garajını açın
- **Emergency Araçlar**: Ambulans ve itfaiye araçları

### 🔧 Tamirci İçin
- **Tamirci Garajı**: E tuşu ile tamirci garajını açın  
- **Çekici Araçları**: Towtruck ve flatbed araçları

### 👤 Oyuncular İçin
- **E Tuşu**: Garaj açma (garaj yakınındayken)
- **/storecar**: Aracı garaja koyma
- **Preview**: Göz ikonuna tıklayarak araç önizlemesi

## 🔗 API Referansı

### Client Events
```lua
-- Garaj açma
TriggerEvent('garage:client:OpenGarage', {garageId = 'legion_garage'})

-- Araç spawn etme
TriggerEvent('garage:client:SpawnVehicle', vehicleData)

-- Araç saklama
TriggerEvent('garage:client:StoreVehicle')
```

### Server Events
```lua
-- Araç listesi alma
TriggerServerEvent('garage:server:GetVehicles', garageId)

-- Araç spawn etme
TriggerServerEvent('garage:server:SpawnVehicle', vehicleId, garageId)

-- Araç saklama
TriggerServerEvent('garage:server:StoreVehicle', plate, garageId, vehicleProps)
```

## 🎨 UI Test Ekranları

### Web Test Ortamı
React UI'yi test etmek için:
```bash
cd frontend
yarn start
# http://localhost:3000 adresinde test edin
```

### Mock Data
Test ortamında örnek araç verileri kullanılır:
- Truffade Adder
- Pegassi Zentorno  
- HVY Insurgent
- Progen T20
- Overflod Entity XF

## 🔒 Güvenlik

- **SQL Injection Koruması**: Parametreli sorgular
- **Input Validation**: Tüm girişler doğrulanır
- **Permission Checks**: Yetki kontrolleri
- **Rate Limiting**: API çağrı sınırları

## 🐛 Sorun Giderme

### Yaygın Sorunlar

**1. Garaj açılmıyor**
```lua
-- qb-target kurulu olduğundan emin olun
-- Config.Garages koordinatlarını kontrol edin
```

**2. Araçlar görünmüyor**
```sql
-- Veritabanı bağlantısını kontrol edin
SELECT * FROM player_vehicles WHERE citizenid = 'YOUR_CITIZEN_ID';
```

**3. UI yüklenmiyor**
```bash
# React build'ini kontrol edin
cd web && npm run build
```

## 📊 Performans

- **Optimized Queries**: Indexli veritabanı sorguları
- **Cached Data**: Sık kullanılan veriler önbelleğe alınır
- **Lazy Loading**: İhtiyaç duyulan veriler yüklenir
- **Memory Management**: Otomatik bellek temizleme

## 🔄 Güncellemeler

### v1.0.0
- ✅ Samsung One UI 7 tasarımı
- ✅ oxmysql entegrasyonu
- ✅ QBCore uyumluluğu
- ✅ Araç preview sistemi
- ✅ Responsive tasarım
- ✅ Admin komutları

## 🤝 Katkıda Bulunma

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Commit yapın (`git commit -m 'Add some amazing feature'`)
4. Push yapın (`git push origin feature/amazing-feature`)
5. Pull Request açın

## 📝 Lisans

Bu proje MIT lisansı altında lisanslanmıştır.

## 📞 Destek

Herhangi bir sorun veya öneri için:
- Discord: [Server Discord](#)
- GitHub Issues: [Sorun Bildir](#)
- Forum: [Community Forum](#)

---

**🚀 Modern FiveM deneyimi için geliştirildi!**