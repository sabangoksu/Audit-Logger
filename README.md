# 🔐 Audit Logger — Linux Komut Denetim Sistemi

Sistemde çalışan her komutu otomatik olarak kaydeden, **silinemeyen** ve **değiştirilemeyen** bir Linux denetim (audit) log sistemidir.

---

## 📋 Özellikler

- ✅ Kullanıcı adı kaydı
- ✅ IP adresi kaydı
- ✅ Çalıştırılan komut kaydı
- ✅ Tarih ve saat kaydı
- ✅ `chattr +a` ile log dosyası kilitleme (root bile silemez)
- ✅ GRUB şifresi ile recovery mode koruması
- ✅ Systemd ile her boot'ta otomatik başlatma
- ✅ Tüm kullanıcılar için otomatik aktif etme
- ✅ Tek komutla otomatik kurulum

---

## 📁 Dosya Yapısı

```
audit-logger/
├── install.sh              # Otomatik kurulum scripti
├── audit-logger.sh         # Ana komut kayıt scripti
└── audit-logger.service    # Systemd servis dosyası
```

---

## 🖥️ Sistem Gereksinimleri

- Ubuntu 20.04 / 22.04 / 24.04 / 26.04
- Bash 4.0+
- Systemd
- Root (sudo) yetkisi

---

## 🚀 Kurulum

### 1. Repoyu İndir

```bash
git clone https://github.com/KULLANICI_ADIN/audit-logger.git
cd audit-logger
```

### 2. Kurulum Scriptine Yetki Ver

```bash
chmod +x install.sh
```

### 3. Kurulumu Başlat

```bash
sudo bash install.sh
```

Kurulum sırasında **GRUB şifresi** belirlemen istenecek. Bu şifreyi unutma!

### 4. Terminali Yeniden Başlat

```bash
exit
ssh kullanici@sunucu_ip
```

---

## 📊 Log Dosyası

```
/var/log/audit-logger/komut_kayit.log
```

### Log Formatı

```
TARIH-SAAT | Kullanici: KULLANICI | IP: IP_ADRESI | Komut: KOMUT
```

### Örnek Çıktı

```
2026-05-23 17:49:48 | Kullanici: admin1 | IP: 192.168.1.100 | Komut: ls -la
2026-05-23 17:50:12 | Kullanici: admin1 | IP: 192.168.1.100 | Komut: sudo apt update
2026-05-23 17:51:03 | Kullanici: root   | IP: 192.168.1.105 | Komut: cat /etc/passwd
```

---

## 🔧 Kullanım Komutları

```bash
# Tüm logları görüntüle
sudo cat /var/log/audit-logger/komut_kayit.log

# Son 50 kaydı görüntüle
sudo tail -50 /var/log/audit-logger/komut_kayit.log

# Belirli kullanıcıyı filtrele
sudo grep "Kullanici: admin1" /var/log/audit-logger/komut_kayit.log

# Belirli tarihe göre filtrele
sudo grep "2026-05-23" /var/log/audit-logger/komut_kayit.log

# Sudo komutlarını ara
sudo grep "sudo" /var/log/audit-logger/komut_kayit.log

# Servis durumunu kontrol et
sudo systemctl status audit-logger
```

---

## 🔒 Güvenlik Detayları

### Log Dosyası Kilidi

```bash
lsattr /var/log/audit-logger/komut_kayit.log
# Çıktı: -----a-------e-- (sadece ekleme yapılabilir)
```

`+a` özelliği sayesinde dosya silinemez, değiştirilemez, sadece yeni satır eklenebilir.

### GRUB Koruması

Kurulum sırasında belirlenen GRUB şifresi recovery mode'a yetkisiz erişimi engeller.

---

## 🗑️ Kaldırma

```bash
sudo systemctl stop audit-logger
sudo systemctl disable audit-logger
sudo rm /etc/systemd/system/audit-logger.service
sudo systemctl daemon-reload
sudo rm /usr/local/bin/audit-logger.sh
sudo chattr -a /var/log/audit-logger/komut_kayit.log
sudo rm -rf /var/log/audit-logger
sudo sed -i '/audit-logger.sh/d' /etc/bash.bashrc
sudo sed -i '/audit-logger.sh/d' /etc/profile
```

---

## 📄 Lisans

MIT License

---

## 👤 Geliştirici

- GitHub: [@KULLANICI_ADIN](https://github.com/KULLANICI_ADIN)
- LinkedIn: [linkedin.com/in/PROFIL_ADIN](https://linkedin.com/in/PROFIL_ADIN)
