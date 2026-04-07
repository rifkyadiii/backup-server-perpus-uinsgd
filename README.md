# Dokumentasi Sistem Backup Otomatis MariaDB

### 1. Setup Akses SSH Key 
Agar script bisa mengirim file ke Server B tanpa meminta password, jalankan perintah ini di **Server A**:

1. **Buat Kunci SSH**: 
   ```bash
   ssh-keygen -t rsa -b 4096
   ```
   *(Tekan ENTER terus sampai selesai, jangan isi password/passphrase saat ditanya).*

2. **Kirim Kunci ke Server B**:
   ```bash
   ssh-copy-id -p 22 username_server_b@ip_server_b
   ```
   *(Ganti dengan user dan IP Server B. Masukkan password Server B saat diminta).*

3. **Uji Coba Koneksi**:
   ```bash
   ssh -p 22 username_server_b@ip_server_b
   ```
   *(Jika langsung masuk ke Server B tanpa diminta password, berarti setup berhasil. Ketik `exit` untuk kembali).*

### 3. Konfigurasi Script
1. Simpan file `backup_db.sh` di Server A, misalnya di `/home/scripts/backup_db.sh`.
2. Beri izin eksekusi pada script:
   ```bash
   chmod +x /home/scripts/backup_db.sh
   ```
3. Buka file tersebut (`nano /home/scripts/backup_db.sh`) dan sesuaikan **hanya** variabel berikut:
   - `DB_USER`: Username Server MariaDB.
   - `DB_PASS`: Password Server MariaDB.
   - `REMOTE_USER`: Username SSH di Server B.
   - `REMOTE_HOST`: IP Address Server B.
   - `REMOTE_DIR`: Folder tujuan di Server B (pastikan foldernya sudah dibuat).

### 4. Penjadwalan Otomatis (Cron Job)
Atur agar script berjalan otomatis setiap **Sabtu jam 02:00 pagi**.

1. Buka pengaturan cron:
   ```bash
   crontab -e
   ```
2. Tambahkan baris ini di paling bawah:
   ```cron
   0 2 * * 6 /home/scripts/backup_db.sh >> /var/log/backup_db.log 2>&1
   ```
   *(Pastikan service cron berjalan: `sudo service cron start` atau `sudo systemctl start cron`)*

---

## 🔍 Cara Monitoring
Untuk mengecek apakah proses backup berjalan lancar atau melihat rincian error:
```bash
# Melihat seluruh log
cat /var/log/backup_db.log

# Melihat proses secara real-time 
tail -f /var/log/backup_db.log
```
