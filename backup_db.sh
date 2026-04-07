#!/bin/bash
# =================================
# SCRIPT AUTOMATED DATABASE BACKUP
# =================================

set -e # Script akan berhenti jika ada error 

# --- [ 1. KONFIGURASI DATABASE SERVER A ] ---
DB_USER="USERNAME"                       # Ganti dengan username asli
DB_PASS="PASSWORD"         # Ganti dengan password asli
BACKUP_DIR="/tmp"                    # Folder temporary

# --- [ 2. KONFIGURASI TUJUAN SERVER B ] ---
REMOTE_USER="user_server_b"          # Username SSH Server B
REMOTE_HOST="192.168.1.xxx"          # IP Address Server B
REMOTE_PORT="22"                     # Port SSH Server B
REMOTE_DIR="/path/ke/backup"         # Folder tujuan di Server B

# --- [ 3. KONFIGURASI RETENTION ] ---
RETENTION_DAYS=30                    # Simpan file di Server B selama 1 bulan

# --- [ 4. MENGAMBIL DAFTAR SEMUA DATABASE ] ---
echo "Mengambil daftar database dari MariaDB..."
DB_NAMES=$(mysql -u$DB_USER -p$DB_PASS -e "SHOW DATABASES;" | grep -Ev "^(Database|information_schema|performance_schema)$")

# --- [ 5. EKSEKUSI BACKUP ] ---
DATE=$(date +"%Y%m%d_%H%M%S")

echo "BACKUP DIMULAI: $(date)"

# Looping untuk setiap database yang ditemukan
for DB in $DB_NAMES; do
    FILENAME="${DB}_backup_$DATE.sql"
    
    echo "--> Memproses Database: $DB"
    
    mysqldump -u$DB_USER -p$DB_PASS --single-transaction $DB > $BACKUP_DIR/$FILENAME
    
    echo "    Mengirim file ke Server B..."
    scp -P $REMOTE_PORT $BACKUP_DIR/$FILENAME $REMOTE_USER@$REMOTE_HOST:$REMOTE_DIR/
    
    echo "    Menghapus file sementara di lokal..."
    rm $BACKUP_DIR/$FILENAME
    
    echo "    Database $DB sukses dikirim."
    echo "----------------------------------------------------------------------"
done

# --- [ 6. PEMBERSIHAN FILE LAMA ] ---
echo "Menjalankan pembersihan file > $RETENTION_DAYS hari di Server B..."
ssh -p $REMOTE_PORT $REMOTE_USER@$REMOTE_HOST "find $REMOTE_DIR -type f -name '*.sql' -mtime +$RETENTION_DAYS -delete"

echo "SEMUA TUGAS SELESAI PADA: $(date)"