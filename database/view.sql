USE printkan;

-- ============================================================================
-- KUMPULAN VIEW - DATABASE PRINTKAN (3 VIEW)
-- Eksekusi di DBeaver menggunakan akun root dengan Alt + X
-- ============================================================================


-- 1. View Operasional Antrean Cetak (Untuk Admin / Operator Mesin)
CREATE OR REPLACE ALGORITHM = TEMPTABLE VIEW view_antrean_pesanan AS
SELECT
    dp.detail_id AS 'ID Detail Pesanan',
    dp.pesanan_id AS 'ID Pesanan',
    u.nama_user AS 'Nama Pemesan',
    u.no_hp_user AS 'Nomor Handphone',
    l.nama_bahan AS 'Bahan Spanduk',
    l.harga_cetak AS 'Harga Cetak per m2',
    dp.panjang AS 'Panjang Spanduk',
    dp.lebar AS 'Lebar Spanduk',
    dp.jumlah_rangkap AS 'Jumlah Rangkap',
    dp.file_url AS 'File URL',
    dp.subtotal AS 'Subtotal Harga',
    p.status AS 'Status Pesanan',
    p.total_harga AS 'Total Tagihan Nota'
FROM detail_pesanan dp
JOIN layanan l ON dp.layanan_id = l.layanan_id
JOIN pesanan p ON dp.pesanan_id = p.pesanan_id
JOIN user u ON p.user_id = u.user_id
ORDER BY dp.detail_id ASC;


-- 2. View Analitik Laporan Pendapatan Harian (Sumber untuk proc_lihat_laporan)
CREATE OR REPLACE ALGORITHM = TEMPTABLE VIEW view_laporan_pendapatan_harian AS
SELECT
    DATE(p.waktu_pesan) AS 'Tanggal',
    COUNT(DISTINCT p.pesanan_id) AS 'Jumlah Transaksi',
    COUNT(dp.detail_id) AS 'Total Spanduk Dicetak',
    SUM(dp.panjang * dp.lebar * dp.jumlah_rangkap) AS 'Total Meter Persegi',
    SUM(dp.subtotal) AS 'Total Omzet'
FROM pesanan p
JOIN detail_pesanan dp ON p.pesanan_id = dp.pesanan_id
GROUP BY DATE(p.waktu_pesan)
ORDER BY DATE(p.waktu_pesan) DESC;


-- 3. View Daftar Data User (Sumber untuk proc_lihat_data_user)
CREATE OR REPLACE VIEW view_user AS
SELECT
    user_id AS 'ID User',
    nama_user AS 'Nama User',
    no_hp_user AS 'No HP User',
    role AS 'Role User'
FROM user;
