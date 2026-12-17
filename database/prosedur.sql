USE printkan;

-- ============================================================================
-- KUMPULAN STORED PROCEDURE - DATABASE PRINTKAN (14 PROSEDUR)
-- Eksekusi di DBeaver menggunakan akun root dengan Alt + X
-- ============================================================================


-- ============================================================================
-- A. PELANGGAN: MEMBUAT PESANAN & MELIHAT STATUS
-- ============================================================================

-- 1. Buat Nota Pesanan Baru (Cek/Daftar User via No HP + Transaction)
DROP PROCEDURE IF EXISTS proc_buat_pesanan;
DELIMITER //
CREATE PROCEDURE proc_buat_pesanan(
    IN p_nama_user VARCHAR(50),
    IN p_no_hp_user VARCHAR(20)
)
BEGIN
    DECLARE v_user_id INT DEFAULT NULL;
    DECLARE v_role VARCHAR(20) DEFAULT NULL;
    DECLARE v_pesanan_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DECLARE v_err_msg VARCHAR(255) DEFAULT 'Transaksi gagal, perubahan dibatalkan.';
        GET DIAGNOSTICS CONDITION 1 v_err_msg = MESSAGE_TEXT;
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_err_msg;
    END;

    IF TRIM(p_nama_user) = '' OR p_nama_user IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validasi Gagal: Nama pelanggan wajib diisi.';
    ELSEIF TRIM(p_no_hp_user) = '' OR p_no_hp_user IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validasi Gagal: Nomor HP wajib diisi.';
    END IF;

    START TRANSACTION;

        IF (SELECT COUNT(*) FROM user WHERE no_hp_user = p_no_hp_user) = 0 THEN
            INSERT INTO user (nama_user, no_hp_user, role)
            VALUES (p_nama_user, p_no_hp_user, 'Pelanggan');

            SET v_user_id = LAST_INSERT_ID();
        ELSE
            SELECT user_id, role INTO v_user_id, v_role
            FROM user
            WHERE no_hp_user = p_no_hp_user;

            IF v_role = 'Admin' THEN
                SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Gagal: Nomor HP terdaftar sebagai Admin, tidak dapat membuat pesanan pelanggan.';
            END IF;
        END IF;

        INSERT INTO pesanan (user_id)
        VALUES (v_user_id);

        SET v_pesanan_id = LAST_INSERT_ID();

    COMMIT;

    SELECT v_user_id AS user_id, v_pesanan_id AS pesanan_id;
END //
DELIMITER ;


-- 2. Tambah Detail Item Spanduk ke Nota (Memanggil Function & Memicu Trigger AFTER INSERT)
DROP PROCEDURE IF EXISTS proc_detail_pesanan;
DELIMITER //
CREATE PROCEDURE proc_detail_pesanan(
    IN p_pesanan_id INT,
    IN p_layanan_id INT,
    IN p_panjang DECIMAL(5,2),
    IN p_lebar DECIMAL(5,2),
    IN p_jumlah_rangkap INT,
    IN p_file_url VARCHAR(255)
)
BEGIN
    DECLARE v_harga_cetak INT DEFAULT NULL;
    DECLARE v_status_pesanan VARCHAR(20) DEFAULT NULL;

    IF p_panjang <= 0 OR p_lebar <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validasi Gagal: Panjang dan lebar harus lebih besar dari 0.';
    ELSEIF p_lebar > 10.00 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validasi Gagal: Lebar spanduk maksimal 10.00 meter.';
    ELSEIF p_jumlah_rangkap <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validasi Gagal: Jumlah rangkap minimal 1.';
    END IF;

    IF (SELECT COUNT(*) FROM pesanan WHERE pesanan_id = p_pesanan_id) = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validasi Gagal: ID Pesanan tidak ditemukan.';
    END IF;

    SELECT status INTO v_status_pesanan
    FROM pesanan
    WHERE pesanan_id = p_pesanan_id;

    IF v_status_pesanan != 'Menunggu' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validasi Gagal: Item tidak bisa ditambahkan karena pesanan sudah diproses atau selesai.';
    END IF;

    SELECT harga_cetak INTO v_harga_cetak
    FROM layanan
    WHERE layanan_id = p_layanan_id;

    IF v_harga_cetak IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validasi Gagal: ID Layanan tidak ditemukan.';
    END IF;

    INSERT INTO detail_pesanan (pesanan_id, layanan_id, panjang, lebar, jumlah_rangkap, file_url, subtotal)
    VALUES (
        p_pesanan_id,
        p_layanan_id,
        p_panjang,
        p_lebar,
        p_jumlah_rangkap,
        p_file_url,
        func_hitung_subtotal(p_panjang, p_lebar, p_jumlah_rangkap, v_harga_cetak)
    );
END //
DELIMITER ;


-- 3. Hapus 1 Item Spanduk pada Nota yang Masih 'Menunggu' (Transaction + FOR UPDATE)
DROP PROCEDURE IF EXISTS proc_hapus_detail_pesanan;
DELIMITER //
CREATE PROCEDURE proc_hapus_detail_pesanan(
    IN p_detail_id INT
)
BEGIN
    DECLARE v_pesanan_id INT;
    DECLARE v_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DECLARE v_err_msg VARCHAR(255) DEFAULT 'Transaksi hapus item gagal, perubahan dibatalkan.';
        GET DIAGNOSTICS CONDITION 1 v_err_msg = MESSAGE_TEXT;
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_err_msg;
    END;

    IF (SELECT COUNT(*) FROM detail_pesanan WHERE detail_id = p_detail_id) = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Gagal: ID Detail Pesanan tidak ditemukan.';
    END IF;

    START TRANSACTION;

        SELECT dp.pesanan_id, p.status INTO v_pesanan_id, v_status
        FROM detail_pesanan AS dp
        JOIN pesanan AS p ON dp.pesanan_id = p.pesanan_id
        WHERE dp.detail_id = p_detail_id
        FOR UPDATE;

        IF v_status != 'Menunggu' THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Validasi Gagal: Item tidak dapat dihapus karena pesanan sudah diproses atau selesai.';
        END IF;

        DELETE FROM detail_pesanan
        WHERE detail_id = p_detail_id;

    COMMIT;

    SELECT pesanan_id, status, total_harga
    FROM pesanan
    WHERE pesanan_id = v_pesanan_id;
END //
DELIMITER ;


-- 4. Pelanggan Melihat Status Pesanan Berdasarkan ID Nota
DROP PROCEDURE IF EXISTS proc_pelanggan_lihat_status_pesanan;
DELIMITER //
CREATE PROCEDURE proc_pelanggan_lihat_status_pesanan(
    IN p_pesanan_id INT
)
BEGIN
    IF (SELECT COUNT(*) FROM pesanan WHERE pesanan_id = p_pesanan_id) = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Gagal: ID Pesanan tidak ditemukan.';
    END IF;

    SELECT
        p.pesanan_id,
        u.nama_user,
        p.waktu_pesan,
        p.status,
        p.total_harga
    FROM pesanan p
    JOIN user u ON p.user_id = u.user_id
    WHERE p.pesanan_id = p_pesanan_id;
END //
DELIMITER ;


-- ============================================================================
-- B. ADMIN: MELIHAT ANTREAN & MENGUBAH STATUS PESANAN
-- ============================================================================

-- 5. Lihat Daftar Antrean Produksi (Pembungkus view_antrean_pesanan)
DROP PROCEDURE IF EXISTS proc_lihat_antrean;
DELIMITER //
CREATE PROCEDURE proc_lihat_antrean()
BEGIN
    SELECT * FROM view_antrean_pesanan;
END //
DELIMITER ;


-- 6. Ubah Status Pengerjaan Pesanan (Mengunci Status 'Diambil')
DROP PROCEDURE IF EXISTS proc_update_status_pesanan;
DELIMITER //
CREATE PROCEDURE proc_update_status_pesanan(
    IN p_pesanan_id INT,
    IN p_status_baru ENUM('Menunggu', 'Diproses', 'Selesai', 'Diambil')
)
BEGIN
    DECLARE v_status_sekarang VARCHAR(20);

    IF (SELECT COUNT(*) FROM pesanan WHERE pesanan_id = p_pesanan_id) = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Gagal: ID Pesanan Tidak Ada';
    END IF;

    SELECT status INTO v_status_sekarang
    FROM pesanan
    WHERE pesanan_id = p_pesanan_id;

    IF v_status_sekarang = 'Diambil' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Gagal: Pesanan yang sudah berstatus Diambil tidak dapat diubah lagi.';
    ELSE
        UPDATE pesanan
        SET status = p_status_baru
        WHERE pesanan_id = p_pesanan_id;
    END IF;
END //
DELIMITER ;


-- ============================================================================
-- C. ADMIN & PELANGGAN: MENGELOLA LAYANAN (CRUD)
-- ============================================================================

-- 7. Lihat Daftar Layanan & Harga Cetak
DROP PROCEDURE IF EXISTS proc_lihat_layanan;
DELIMITER //
CREATE PROCEDURE proc_lihat_layanan()
BEGIN
    SELECT layanan_id, nama_bahan, harga_cetak
    FROM layanan
    ORDER BY layanan_id ASC;
END //
DELIMITER ;


-- 8. Tambah Jenis Layanan Baru
DROP PROCEDURE IF EXISTS proc_tambah_layanan;
DELIMITER //
CREATE PROCEDURE proc_tambah_layanan(
    IN p_nama_bahan VARCHAR(30),
    IN p_harga_cetak INT
)
BEGIN
    IF TRIM(p_nama_bahan) = '' OR p_nama_bahan IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validasi Gagal: Nama bahan wajib diisi.';
    ELSEIF p_harga_cetak <= 0 OR p_harga_cetak IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validasi Gagal: Harga cetak harus lebih besar dari 0.';
    ELSEIF (SELECT COUNT(*) FROM layanan WHERE LOWER(nama_bahan) = LOWER(TRIM(p_nama_bahan))) > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validasi Gagal: Nama bahan sudah terdaftar.';
    END IF;

    INSERT INTO layanan (nama_bahan, harga_cetak)
    VALUES (TRIM(p_nama_bahan), p_harga_cetak);

    SELECT LAST_INSERT_ID() AS layanan_id;
END //
DELIMITER ;


-- 9. Ubah Nama Bahan / Harga Cetak Layanan
DROP PROCEDURE IF EXISTS proc_ubah_layanan;
DELIMITER //
CREATE PROCEDURE proc_ubah_layanan(
    IN p_layanan_id INT,
    IN p_nama_bahan VARCHAR(30),
    IN p_harga_cetak INT
)
BEGIN
    IF (SELECT COUNT(*) FROM layanan WHERE layanan_id = p_layanan_id) = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validasi Gagal: ID Layanan tidak ditemukan.';
    ELSEIF TRIM(p_nama_bahan) = '' OR p_nama_bahan IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validasi Gagal: Nama bahan wajib diisi.';
    ELSEIF p_harga_cetak <= 0 OR p_harga_cetak IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validasi Gagal: Harga cetak harus lebih besar dari 0.';
    ELSEIF (SELECT COUNT(*) FROM layanan WHERE LOWER(nama_bahan) = LOWER(TRIM(p_nama_bahan)) AND layanan_id != p_layanan_id) > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validasi Gagal: Nama bahan sudah digunakan oleh layanan lain.';
    END IF;

    UPDATE layanan
    SET nama_bahan = TRIM(p_nama_bahan),
        harga_cetak = p_harga_cetak
    WHERE layanan_id = p_layanan_id;
END //
DELIMITER ;


-- 10. Hapus Jenis Layanan (Memicu Trigger trg_hapus_layanan -> kurangi_total_harga)
DROP PROCEDURE IF EXISTS proc_hapus_layanan;
DELIMITER //
CREATE PROCEDURE proc_hapus_layanan(
    IN p_layanan_id INT
)
BEGIN
    IF (SELECT COUNT(*) FROM layanan WHERE layanan_id = p_layanan_id) = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validasi Gagal: ID Layanan tidak ditemukan.';
    ELSE
        DELETE FROM layanan WHERE layanan_id = p_layanan_id;
    END IF;
END //
DELIMITER ;


-- ============================================================================
-- D. ADMIN: LAPORAN PENDAPATAN MULTI-PERIODE
-- ============================================================================

-- 11. Lihat Laporan Pendapatan (Harian, Mingguan, Bulanan, Tahunan)
DROP PROCEDURE IF EXISTS proc_lihat_laporan;
DELIMITER //
CREATE PROCEDURE proc_lihat_laporan(
    IN p_periode ENUM('Harian', 'Mingguan', 'Bulanan', 'Tahunan')
)
BEGIN
    IF p_periode = 'Harian' THEN
        SELECT
            `Tanggal` AS `Periode`,
            `Jumlah Transaksi`,
            `Total Spanduk Dicetak`,
            `Total Meter Persegi`,
            `Total Omzet`
        FROM view_laporan_pendapatan_harian;

    ELSEIF p_periode = 'Mingguan' THEN
        SELECT
            DATE_FORMAT(`Tanggal`, '%Y - Minggu ke-%u') AS `Periode`,
            SUM(`Jumlah Transaksi`) AS `Jumlah Transaksi`,
            SUM(`Total Spanduk Dicetak`) AS `Total Spanduk Dicetak`,
            SUM(`Total Meter Persegi`) AS `Total Meter Persegi`,
            SUM(`Total Omzet`) AS `Total Omzet`
        FROM view_laporan_pendapatan_harian
        GROUP BY DATE_FORMAT(`Tanggal`, '%Y - Minggu ke-%u')
        ORDER BY DATE_FORMAT(`Tanggal`, '%Y - Minggu ke-%u') DESC;

    ELSEIF p_periode = 'Bulanan' THEN
        SELECT
            DATE_FORMAT(`Tanggal`, '%Y-%m') AS `Periode`,
            SUM(`Jumlah Transaksi`) AS `Jumlah Transaksi`,
            SUM(`Total Spanduk Dicetak`) AS `Total Spanduk Dicetak`,
            SUM(`Total Meter Persegi`) AS `Total Meter Persegi`,
            SUM(`Total Omzet`) AS `Total Omzet`
        FROM view_laporan_pendapatan_harian
        GROUP BY DATE_FORMAT(`Tanggal`, '%Y-%m')
        ORDER BY DATE_FORMAT(`Tanggal`, '%Y-%m') DESC;

    ELSEIF p_periode = 'Tahunan' THEN
        SELECT
            YEAR(`Tanggal`) AS `Periode`,
            SUM(`Jumlah Transaksi`) AS `Jumlah Transaksi`,
            SUM(`Total Spanduk Dicetak`) AS `Total Spanduk Dicetak`,
            SUM(`Total Meter Persegi`) AS `Total Meter Persegi`,
            SUM(`Total Omzet`) AS `Total Omzet`
        FROM view_laporan_pendapatan_harian
        GROUP BY YEAR(`Tanggal`)
        ORDER BY YEAR(`Tanggal`) DESC;
    END IF;
END //
DELIMITER ;


-- ============================================================================
-- E. ADMIN: UTILITAS HAPUS & RBAC
-- ============================================================================

-- 12. Hapus 1 Nota Pesanan Beserta Seluruh Itemnya (Transaction)
DROP PROCEDURE IF EXISTS proc_hapus_pesanan;
DELIMITER //
CREATE PROCEDURE proc_hapus_pesanan(
    IN p_pesanan_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DECLARE v_err_msg VARCHAR(255) DEFAULT 'Transaksi hapus gagal, perubahan dibatalkan.';
        GET DIAGNOSTICS CONDITION 1 v_err_msg = MESSAGE_TEXT;
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_err_msg;
    END;

    IF (SELECT COUNT(*) FROM pesanan WHERE pesanan_id = p_pesanan_id) = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Gagal: ID Pesanan tidak ditemukan';
    END IF;

    START TRANSACTION;

        DELETE FROM detail_pesanan WHERE pesanan_id = p_pesanan_id;
        DELETE FROM pesanan WHERE pesanan_id = p_pesanan_id;

    COMMIT;
END //
DELIMITER ;


-- 13. Hapus User Beserta Seluruh Pesanan & Detailnya (Transaction + Temporary Table)
DROP PROCEDURE IF EXISTS proc_hapus_user;
DELIMITER //
CREATE PROCEDURE proc_hapus_user(
    IN p_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DECLARE v_err_msg VARCHAR(255) DEFAULT 'Transaksi hapus gagal, perubahan dibatalkan.';
        GET DIAGNOSTICS CONDITION 1 v_err_msg = MESSAGE_TEXT;
        ROLLBACK;
        DROP TEMPORARY TABLE IF EXISTS tmp_pesanan_user;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_err_msg;
    END;

    IF (SELECT COUNT(*) FROM user WHERE user_id = p_user_id) = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Gagal: ID User tidak ditemukan';
    END IF;

    START TRANSACTION;

        DROP TEMPORARY TABLE IF EXISTS tmp_pesanan_user;
        CREATE TEMPORARY TABLE tmp_pesanan_user AS
        SELECT pesanan_id FROM pesanan WHERE user_id = p_user_id;

        DELETE FROM detail_pesanan
        WHERE pesanan_id IN (SELECT pesanan_id FROM tmp_pesanan_user);

        DELETE FROM pesanan WHERE user_id = p_user_id;

        DELETE FROM user WHERE user_id = p_user_id;

        DROP TEMPORARY TABLE IF EXISTS tmp_pesanan_user;

    COMMIT;
END //
DELIMITER ;


-- 14. Cek Role User untuk RBAC di Lapisan API
DROP PROCEDURE IF EXISTS proc_cek_role_user;
DELIMITER //
CREATE PROCEDURE proc_cek_role_user(
    IN p_user_id INT
)
BEGIN
    SELECT user_id, nama_user, role
    FROM user
    WHERE user_id = p_user_id;
END //
DELIMITER ;


-- 15. Lihat Daftar User (Admin)
DROP PROCEDURE IF EXISTS proc_lihat_user;
DELIMITER //
CREATE PROCEDURE proc_lihat_user()
BEGIN
    SELECT user_id, nama_user, no_hp_user, ROLE
    FROM user
    ORDER BY user_id ASC;
END //
DELIMITER ;


-- 16. Lihat Data User (Pembungkus view_user)
DROP PROCEDURE IF EXISTS proc_lihat_data_user;
DELIMITER //
CREATE PROCEDURE proc_lihat_data_user()
BEGIN
    SELECT * FROM view_user;
END //
DELIMITER ;
