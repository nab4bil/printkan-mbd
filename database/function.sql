USE printkan;

-- ============================================================================
-- KUMPULAN STORED FUNCTION - DATABASE PRINTKAN (1 FUNCTION)
-- Eksekusi di DBeaver menggunakan akun root dengan Alt + X
-- ============================================================================


-- 1. Kalkulasi Subtotal Harga Spanduk (Panjang x Lebar x Jumlah Rangkap x Harga per m2)
DROP FUNCTION IF EXISTS func_hitung_subtotal;
DELIMITER //
CREATE FUNCTION func_hitung_subtotal(
    p_panjang DECIMAL(5,2),
    p_lebar DECIMAL(5,2),
    p_jumlah_rangkap INT,
    p_harga_cetak INT
) RETURNS INT
DETERMINISTIC
BEGIN
    RETURN (p_panjang * p_lebar) * p_jumlah_rangkap * p_harga_cetak;
END //
DELIMITER ;
