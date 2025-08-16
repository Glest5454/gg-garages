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

### Yeni Config Özellikleri

```lua
-- Meslek Garajları
Config.JobGarages = {
    ['police_garage'] = {
        name = 'Police Department Garage',
        coords = vector3(454.6, -1017.4, 28.4),
        spawn = vector4(438.4, -1018.3, 27.7, 90.0),
        camera = vector3(445.0, -1010.0, 35.0),
        previewCoords = vector4(448.2, -1014.8, 27.7, 180.0), -- PREVIEW KOORDİNATLARI
        job = 'police',
        type = 'job'
    }
}

-- Impound Ayarları  
Config.Impound = {
    enabled = true,
    impoundMoney = true, -- Para karşılığı geri alma
    defaultPrice = 500,
    priceMultiplier = {
        ['super'] = 3.0,
        ['sports'] = 2.0,
        ['emergency'] = 0.5
    }
}

-- Preview Ayarları
Config.Preview = {
    enabled = true,
    autoRotate = true,
    rotationSpeed = 0.5,
    cameraDistance = 8.0,
    maxPreviewTime = 30000 -- 30 saniye max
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

### v2.0.0 - Advanced Features Update
- ✅ **Modal Container UI**: Centered, responsive, modern container design
- ✅ **Vehicle Transfer System**: Transfer between compatible garages
- ✅ **Vehicle Sharing System**: Share vehicles with other players
- ✅ **Multi-Type Support**: Cars, boats, planes, helicopters
- ✅ **Gang Garages**: Ballas, Vagos and custom gang garages
- ✅ **Enhanced Statistics**: Advanced tracking and analytics
- ✅ **Backup System**: Auto-backup and maintenance
- ✅ **Security Features**: Anti-duplication, rate limiting
- ✅ **Tabbed Interface**: Vehicles, Statistics, Management tabs
- ✅ **Advanced Config**: 300+ configuration options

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