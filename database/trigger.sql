USE printkan;

-- ============================================================================
-- KUMPULAN TRIGGER - DATABASE PRINTKAN (3 TRIGGER)
-- Eksekusi di DBeaver menggunakan akun root dengan Alt + X
-- ============================================================================


-- 1. Automasi Penambahan total_harga Saat Item Spanduk Ditambahkan
DROP TRIGGER IF EXISTS hitung_total_harga;
DELIMITER //
CREATE TRIGGER hitung_total_harga
AFTER INSERT ON detail_pesanan
FOR EACH ROW
BEGIN
    UPDATE pesanan
    SET total_harga = total_harga + NEW.subtotal
    WHERE pesanan_id = NEW.pesanan_id;
END //
DELIMITER ;


-- 2. Automasi Pengurangan total_harga Saat Item Spanduk Dihapus
DROP TRIGGER IF EXISTS kurangi_total_harga;
DELIMITER //
CREATE TRIGGER kurangi_total_harga
AFTER DELETE ON detail_pesanan
FOR EACH ROW
BEGIN
    UPDATE pesanan
    SET total_harga = total_harga - OLD.subtotal
    WHERE pesanan_id = OLD.pesanan_id;
END //
DELIMITER ;


-- 3. Pembersihan Otomatis detail_pesanan Sebelum Layanan Dihapus
DROP TRIGGER IF EXISTS trg_hapus_layanan;
DELIMITER //
CREATE TRIGGER trg_hapus_layanan
BEFORE DELETE ON layanan
FOR EACH ROW
BEGIN
    DELETE FROM detail_pesanan
    WHERE layanan_id = OLD.layanan_id;
END //
DELIMITER ;
