-- ============================================================================
-- SKEMA DATABASE & HAK AKSES (DDL + DCL) - PRINTKAN
-- Urutan eksekusi jika membangun ulang dari awal:
-- 1. schema.sql -> 2. function.sql -> 3. trigger.sql -> 4. view.sql -> 5. prosedur.sql
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `printkan`
    DEFAULT CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE `printkan`;

CREATE TABLE IF NOT EXISTS `user` (
    `user_id` int NOT NULL AUTO_INCREMENT,
    `nama_user` varchar(50) NOT NULL,
    `no_hp_user` varchar(20) NOT NULL,
    `role` enum('Admin','Pelanggan') NOT NULL DEFAULT 'Pelanggan',
    PRIMARY KEY (`user_id`),
    UNIQUE KEY `no_hp_user` (`no_hp_user`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `layanan` (
    `layanan_id` int NOT NULL AUTO_INCREMENT,
    `nama_bahan` varchar(30) NOT NULL,
    `harga_cetak` int NOT NULL,
    PRIMARY KEY (`layanan_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `pesanan` (
    `pesanan_id` int NOT NULL AUTO_INCREMENT,
    `user_id` int NOT NULL,
    `waktu_pesan` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `status` enum('Menunggu','Diproses','Selesai','Diambil') NOT NULL DEFAULT 'Menunggu',
    `total_harga` int NOT NULL DEFAULT '0',
    PRIMARY KEY (`pesanan_id`),
    KEY `fk_id_user` (`user_id`),
    CONSTRAINT `fk_id_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `detail_pesanan` (
    `detail_id` int NOT NULL AUTO_INCREMENT,
    `pesanan_id` int NOT NULL,
    `layanan_id` int NOT NULL,
    `panjang` decimal(5,2) NOT NULL,
    `lebar` decimal(5,2) NOT NULL,
    `jumlah_rangkap` int NOT NULL,
    `file_url` varchar(255) NOT NULL,
    `subtotal` int NOT NULL,
    PRIMARY KEY (`detail_id`),
    KEY `fk_id_pesanan` (`pesanan_id`),
    KEY `fk_id_layanan` (`layanan_id`),
    CONSTRAINT `fk_id_layanan` FOREIGN KEY (`layanan_id`) REFERENCES `layanan` (`layanan_id`),
    CONSTRAINT `fk_id_pesanan` FOREIGN KEY (`pesanan_id`) REFERENCES `pesanan` (`pesanan_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ============================================================================
-- DCL: Akun Layanan API (EXECUTE-Only)
-- Ganti password sebelum dieksekusi di server lokal/produksi
-- ============================================================================
-- CREATE USER 'api_printkan'@'localhost' IDENTIFIED BY 'GANTI_PASSWORD_DISINI';
-- GRANT EXECUTE ON printkan.* TO 'api_printkan'@'localhost';
