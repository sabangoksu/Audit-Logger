#!/bin/bash
# Audit Logger - Kurulum Scripti (GRUB Korumalı)

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

ok()   { echo -e "${GREEN}[OK]${NC} $1"; }
err()  { echo -e "${RED}[HATA]${NC} $1"; exit 1; }
info() { echo -e "${YELLOW}[BİLGİ]${NC} $1"; }

echo "=================================================="
echo "   AUDIT LOGGER - Kurulum Basliyor"
echo "=================================================="

[ "$EUID" -ne 0 ] && err "Root yetkisi gerekli. 'sudo bash install.sh' ile calistirin."

echo ""
echo "[1/6] Log dizini olusturuluyor..."
mkdir -p /var/log/audit-logger
touch /var/log/audit-logger/komut_kayit.log
chmod 733 /var/log/audit-logger
chmod 622 /var/log/audit-logger/komut_kayit.log
ok "Log dizini hazir."

echo "[2/6] Dosyalar kopyalaniyor..."
cp audit-logger.sh /usr/local/bin/audit-logger.sh
chmod +x /usr/local/bin/audit-logger.sh
ok "Dosyalar kopyalandi."

echo "[3/6] Tum kullanicilar icin aktif ediliyor..."
HOOK='[ -f /usr/local/bin/audit-logger.sh ] && source /usr/local/bin/audit-logger.sh'
grep -qF 'audit-logger.sh' /etc/bash.bashrc || echo -e "\n$HOOK" >> /etc/bash.bashrc
grep -qF 'audit-logger.sh' /etc/profile     || echo -e "\n$HOOK" >> /etc/profile
ok "Tum kullanicilar icin aktif edildi."

echo "[4/6] Servis yukleniyor..."
cp audit-logger.service /etc/systemd/system/
systemctl daemon-reload
systemctl enable audit-logger.service
systemctl start audit-logger.service
ok "Servis yuklendi ve baslatildi."

echo "[5/6] Log dosyasi kilitleniyor..."
chattr +a /var/log/audit-logger/komut_kayit.log
ok "Log dosyasi kilitleniyor (sadece ekleme yapilabilir)."

echo ""
echo "[6/6] GRUB sifresi ayarlaniyor..."
echo "=================================================="
info "Recovery mode'a izinsiz erisimi engellemek icin"
info "GRUB'a bir sifre belirleyeceksiniz."
echo "=================================================="
echo ""

while true; do
    echo -n "GRUB sifresi girin: "
    read -s GRUB_PASS1
    echo ""
    echo -n "GRUB sifresi tekrar girin: "
    read -s GRUB_PASS2
    echo ""
    if [ "$GRUB_PASS1" != "$GRUB_PASS2" ]; then
        echo -e "${RED}Sifreler eslesmiyor, tekrar deneyin.${NC}"
    elif [ ${#GRUB_PASS1} -lt 6 ]; then
        echo -e "${RED}Sifre en az 6 karakter olmali.${NC}"
    else
        break
    fi
done

info "GRUB hash olusturuluyor..."
GRUB_HASH=$(echo -e "$GRUB_PASS1\n$GRUB_PASS1" | grub-mkpasswd-pbkdf2 2>/dev/null | grep -o 'grub.pbkdf2.*')

if [ -z "$GRUB_HASH" ]; then
    err "GRUB hash olusturulamadi! 'grub-common' paketi yuklu mu kontrol edin."
fi

cat >> /etc/grub.d/40_custom << EOF

# Audit Logger - GRUB Korumasi
set superusers="root"
password_pbkdf2 root $GRUB_HASH
EOF

update-grub 2>/dev/null
ok "GRUB sifresi basariyla ayarlandi."

echo ""
echo "=================================================="
echo -e "${GREEN}   KURULUM TAMAMLANDI!${NC}"
echo "=================================================="
echo ""
echo "Log dosyasi    : /var/log/audit-logger/komut_kayit.log"
echo "Log goruntule  : sudo cat /var/log/audit-logger/komut_kayit.log"
echo "GRUB korumasi  : AKTIF"
echo ""
echo "NOT: Yeni terminal actiginizda kayit otomatik baslar."
echo "NOT: GRUB sifrenizi unutmayin!"
