-- PROYEK UTS ELECTROMART | MySQL 8.0+ | DBeaver
-- Jalankan sebagai user admin MySQL. Script membuat ulang database electromart.
-- Jika ada database lama yang penting, backup terlebih dahulu.

CREATE DATABASE IF NOT EXISTS electromart;
USE electromart;

SET FOREIGN_KEY_CHECKS=0;
DROP VIEW IF EXISTS View_Produk_Aksesoris, View_Stok_Rendah,
 View_Laporan_Penjualan, View_Transaksi, View_Produk;
DROP TRIGGER IF EXISTS validasi_penjualan;
DROP TRIGGER IF EXISTS update_stok_penjualan;
DROP PROCEDURE IF EXISTS SP_Tampil_Produk;
DROP PROCEDURE IF EXISTS SP_Tambah_Produk;
DROP PROCEDURE IF EXISTS SP_Ubah_Harga;
DROP FUNCTION IF EXISTS hitung_total;
DROP FUNCTION IF EXISTS hitung_diskon;
DROP TABLE IF EXISTS log_stok, detail_penjualan, penjualan,
 pegawai, pelanggan, produk;
SET FOREIGN_KEY_CHECKS=1;

-- 1. STRUKTUR 6 TABEL
CREATE TABLE produk (
 id_produk VARCHAR(10) PRIMARY KEY,
 nama_produk VARCHAR(100) NOT NULL,
 kategori VARCHAR(50) NOT NULL,
 harga DECIMAL(12,2) NOT NULL,
 stok INT NOT NULL DEFAULT 0,
 CHECK(harga>=0), CHECK(stok>=0)
) ENGINE=InnoDB;

CREATE TABLE pelanggan (
 id_pelanggan VARCHAR(10) PRIMARY KEY,
 nama_pelanggan VARCHAR(100) NOT NULL,
 email VARCHAR(100) NOT NULL UNIQUE,
 no_hp VARCHAR(20), alamat TEXT
) ENGINE=InnoDB;

CREATE TABLE pegawai (
 id_pegawai VARCHAR(10) PRIMARY KEY,
 nama_pegawai VARCHAR(100) NOT NULL,
 peran VARCHAR(30) NOT NULL,
 email VARCHAR(100) NOT NULL UNIQUE,
 no_hp VARCHAR(20)
) ENGINE=InnoDB;

CREATE TABLE penjualan (
 id_penjualan VARCHAR(10) PRIMARY KEY,
 tanggal DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 id_pelanggan VARCHAR(10) NOT NULL,
 id_pegawai VARCHAR(10) NOT NULL,
 total_harga DECIMAL(12,2) NOT NULL DEFAULT 0,
 diskon DECIMAL(12,2) NOT NULL DEFAULT 0,
 total_bayar DECIMAL(12,2) NOT NULL DEFAULT 0,
 FOREIGN KEY(id_pelanggan) REFERENCES pelanggan(id_pelanggan),
 FOREIGN KEY(id_pegawai) REFERENCES pegawai(id_pegawai)
) ENGINE=InnoDB;

CREATE TABLE detail_penjualan (
 id_detail INT AUTO_INCREMENT PRIMARY KEY,
 id_penjualan VARCHAR(10) NOT NULL,
 id_produk VARCHAR(10) NOT NULL,
 jumlah INT NOT NULL,
 harga_satuan DECIMAL(12,2) NOT NULL,
 subtotal DECIMAL(12,2) NOT NULL,
 FOREIGN KEY(id_penjualan) REFERENCES penjualan(id_penjualan),
 FOREIGN KEY(id_produk) REFERENCES produk(id_produk),
 CHECK(jumlah>0), CHECK(harga_satuan>=0), CHECK(subtotal>=0)
) ENGINE=InnoDB;

CREATE TABLE log_stok (
 id_log INT AUTO_INCREMENT PRIMARY KEY,
 id_produk VARCHAR(10) NOT NULL,
 jumlah_perubahan INT NOT NULL,
 tipe_transaksi VARCHAR(20) NOT NULL,
 keterangan VARCHAR(255),
 tanggal DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(id_produk) REFERENCES produk(id_produk)
) ENGINE=InnoDB;

-- 2. DATASET DARI PDF (stok produk adalah stok akhir pada dokumen)
INSERT INTO produk VALUES
('PRD001','Laptop Asus ZenBook 14','Laptop',14500000,15),
('PRD002','Mouse Wireless Logitech M330','Aksesoris',250000,50),
('PRD003','Keyboard Mekanikal Keychron K2','Aksesoris',1200000,3),
('PRD004','Monitor LG 27 Inch IPS','Monitor',3200000,8),
('PRD005','Smartphone Samsung Galaxy S23','Smartphone',12999000,10),
('PRD006','Smart TV Sony 55 Inch 4K','TV',8500000,2),
('PRD007','Headphone Sony WH-1000XM5','Audio',4499000,12),
('PRD008','Flashdisk SanDisk 64GB','Aksesoris',85000,100),
('PRD009','Printer Epson EcoTank L3210','Periferal',2400000,4),
('PRD010','Webcam Logitech C920','Aksesoris',950000,25);

INSERT INTO pelanggan VALUES
('PLG001','Budi Santoso','budi.santoso@email.com','085611223344','Jl. Merdeka No. 12, Jakarta'),
('PLG002','Siti Aminah','siti.aminah@email.com','085622334455','Jl. Mawar No. 5, Bandung'),
('PLG003','Rian Hidayat','rian.hidayat@email.com','085633445566','Jl. Pemuda No. 88, Surabaya'),
('PLG004','Dewi Lestari','dewi.lestari@email.com','085644556677','Jl. Diponegoro No. 45, Semarang'),
('PLG005','Ahmad Fauzi','ahmad.fauzi@email.com','085655667788','Jl. Gajah Mada No. 20, Yogyakarta');

INSERT INTO pegawai VALUES
('PGW001','Andi Wijaya','role_admin','andi.admin@electromart.com','081234567890'),
('PGW002','Maya Putri','role_penjualan','maya.sales@electromart.com','081234567891'),
('PGW003','Eko Prasetyo','role_gudang','eko.gudang@electromart.com','081234567892'),
('PGW004','Hendra Gunawan','role_manajer','hendra.manager@electromart.com','081234567893');

INSERT INTO penjualan VALUES
('TRX001','2026-11-01 10:15:00','PLG001','PGW002',15000000,1500000,13500000),
('TRX002','2026-11-03 14:30:00','PLG002','PGW002',850000,0,850000),
('TRX003','2026-11-05 11:00:00','PLG003','PGW002',4400000,440000,3960000),
('TRX004','2026-11-08 16:45:00','PLG004','PGW002',12999000,1299900,11699100);

INSERT INTO detail_penjualan
(id_detail,id_penjualan,id_produk,jumlah,harga_satuan,subtotal)
VALUES
(1,'TRX001','PRD001',1,14500000,14500000),
(2,'TRX001','PRD002',2,250000,500000),
(3,'TRX002','PRD008',10,85000,850000),
(4,'TRX003','PRD003',1,1200000,1200000),
(5,'TRX003','PRD004',1,3200000,3200000),
(6,'TRX004','PRD005',1,12999000,12999000);

INSERT INTO log_stok
(id_produk,jumlah_perubahan,tipe_transaksi,keterangan,tanggal)
VALUES
('PRD001',16,'MASUK','Stok awal distributor','2026-10-25 08:00:00'),
('PRD001',-1,'KELUAR','Pengurangan stok TRX001','2026-11-01 10:15:00'),
('PRD002',52,'MASUK','Stok awal distributor','2026-10-25 08:00:00'),
('PRD002',-2,'KELUAR','Pengurangan stok TRX001','2026-11-01 10:15:00'),
('PRD008',110,'MASUK','Stok awal distributor','2026-10-25 08:00:00'),
('PRD008',-10,'KELUAR','Pengurangan stok TRX002','2026-11-03 14:30:00'),
('PRD003',4,'MASUK','Stok awal distributor','2026-10-25 08:00:00'),
('PRD003',-1,'KELUAR','Pengurangan stok TRX003','2026-11-05 11:00:00'),
('PRD004',9,'MASUK','Stok awal distributor','2026-10-25 08:00:00'),
('PRD004',-1,'KELUAR','Pengurangan stok TRX003','2026-11-05 11:00:00'),
('PRD005',11,'MASUK','Stok awal distributor','2026-10-25 08:00:00'),
('PRD005',-1,'KELUAR','Pengurangan stok TRX004','2026-11-08 16:45:00');

-- 3. INDEXING: dua single-column dan satu composite index
CREATE INDEX idx_produk_kategori ON produk(kategori);
CREATE INDEX idx_penjualan_tanggal ON penjualan(tanggal);
CREATE INDEX idx_penjualan_pelanggan_tanggal ON penjualan(id_pelanggan,tanggal);
SHOW INDEX FROM produk;
SHOW INDEX FROM penjualan;
SELECT * FROM produk WHERE kategori='Aksesoris';
SELECT * FROM penjualan WHERE tanggal >= '2026-11-01';
SELECT * FROM penjualan
 WHERE id_pelanggan='PLG001' AND tanggal>='2026-11-01';

-- 4. ROLE DAN HAK AKSES (memerlukan user admin MySQL)
CREATE ROLE IF NOT EXISTS role_admin, role_penjualan, role_gudang, role_manajer;
GRANT ALL PRIVILEGES ON electromart.* TO role_admin;
GRANT SELECT ON electromart.produk TO role_penjualan;
GRANT SELECT ON electromart.pelanggan TO role_penjualan;
GRANT SELECT,INSERT ON electromart.penjualan TO role_penjualan;
GRANT SELECT,INSERT ON electromart.detail_penjualan TO role_penjualan;
GRANT SELECT ON electromart.produk TO role_gudang;
GRANT UPDATE(stok) ON electromart.produk TO role_gudang;
GRANT SELECT,INSERT ON electromart.log_stok TO role_gudang;
GRANT SELECT ON electromart.produk TO role_manajer;
GRANT SELECT ON electromart.pelanggan TO role_manajer;
GRANT SELECT ON electromart.pegawai TO role_manajer;
GRANT SELECT ON electromart.penjualan TO role_manajer;
GRANT SELECT ON electromart.detail_penjualan TO role_manajer;
GRANT SELECT ON electromart.log_stok TO role_manajer;

CREATE USER IF NOT EXISTS 'user_admin'@'localhost' IDENTIFIED BY 'AdminGanti123!';
CREATE USER IF NOT EXISTS 'user_penjualan'@'localhost' IDENTIFIED BY 'SalesGanti123!';
CREATE USER IF NOT EXISTS 'user_gudang'@'localhost' IDENTIFIED BY 'GudangGanti123!';
CREATE USER IF NOT EXISTS 'user_manajer'@'localhost' IDENTIFIED BY 'ManajerGanti123!';
GRANT role_admin TO 'user_admin'@'localhost';
GRANT role_penjualan TO 'user_penjualan'@'localhost';
GRANT role_gudang TO 'user_gudang'@'localhost';
GRANT role_manajer TO 'user_manajer'@'localhost';
SET DEFAULT ROLE role_admin TO 'user_admin'@'localhost';
SET DEFAULT ROLE role_penjualan TO 'user_penjualan'@'localhost';
SET DEFAULT ROLE role_gudang TO 'user_gudang'@'localhost';
SET DEFAULT ROLE role_manajer TO 'user_manajer'@'localhost';
SHOW GRANTS FOR role_admin;
SHOW GRANTS FOR role_penjualan;
SHOW GRANTS FOR role_gudang;
SHOW GRANTS FOR role_manajer;

-- 5. FUNCTION DAN TRIGGER
DELIMITER $$
CREATE FUNCTION hitung_total(p_harga DECIMAL(12,2), p_jumlah INT)
RETURNS DECIMAL(12,2) DETERMINISTIC NO SQL
BEGIN
 RETURN p_harga*p_jumlah;
END$$

CREATE FUNCTION hitung_diskon(p_total DECIMAL(12,2))
RETURNS DECIMAL(12,2) DETERMINISTIC NO SQL
BEGIN
 IF p_total>=1000000 THEN RETURN p_total*0.10; END IF;
 RETURN 0;
END$$

CREATE TRIGGER validasi_penjualan
BEFORE INSERT ON detail_penjualan
FOR EACH ROW
BEGIN
 DECLARE v_stok INT DEFAULT NULL;
 DECLARE v_harga DECIMAL(12,2) DEFAULT NULL;
 IF NEW.jumlah IS NULL OR NEW.jumlah<=0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Jumlah pembelian harus lebih dari nol';
 END IF;
 SELECT stok,harga INTO v_stok,v_harga
 FROM produk WHERE id_produk=NEW.id_produk;
 IF v_stok IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Produk tidak ditemukan';
 END IF;
 IF NEW.jumlah>v_stok THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Stok produk tidak mencukupi';
 END IF;
 SET NEW.harga_satuan=v_harga;
 SET NEW.subtotal=hitung_total(v_harga,NEW.jumlah);
END$$

CREATE TRIGGER update_stok_penjualan
AFTER INSERT ON detail_penjualan
FOR EACH ROW
BEGIN
 DECLARE v_total DECIMAL(12,2);
 UPDATE produk SET stok=stok-NEW.jumlah WHERE id_produk=NEW.id_produk;
 INSERT INTO log_stok(id_produk,jumlah_perubahan,tipe_transaksi,keterangan,tanggal)
 VALUES(NEW.id_produk,0-NEW.jumlah,'KELUAR',
 CONCAT('Pengurangan stok dari ',NEW.id_penjualan),NOW());
 SELECT COALESCE(SUM(subtotal),0) INTO v_total
 FROM detail_penjualan WHERE id_penjualan=NEW.id_penjualan;
 UPDATE penjualan
 SET total_harga=v_total,
     diskon=hitung_diskon(v_total),
     total_bayar=v_total-hitung_diskon(v_total)
 WHERE id_penjualan=NEW.id_penjualan;
END$$
DELIMITER ;

SELECT hitung_total(250000,2) AS total;
SELECT hitung_diskon(1500000) AS diskon_10_persen;
SELECT hitung_diskon(850000) AS tanpa_diskon;

-- 6. STORED PROCEDURE
DELIMITER $$
CREATE PROCEDURE SP_Tampil_Produk()
BEGIN
 SELECT id_produk,nama_produk,kategori,harga,stok FROM produk ORDER BY id_produk;
END$$

CREATE PROCEDURE SP_Tambah_Produk(
 IN p_id VARCHAR(10), IN p_nama VARCHAR(100),
 IN p_kategori VARCHAR(50), IN p_harga DECIMAL(12,2), IN p_stok INT
)
BEGIN
 IF p_harga<0 OR p_stok<0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Harga/stok tidak boleh negatif';
 END IF;
 INSERT INTO produk VALUES(p_id,p_nama,p_kategori,p_harga,p_stok);
END$$

CREATE PROCEDURE SP_Ubah_Harga(IN p_id VARCHAR(10), IN p_harga_baru DECIMAL(12,2))
BEGIN
 IF p_harga_baru<0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Harga tidak boleh negatif';
 END IF;
 UPDATE produk SET harga=p_harga_baru WHERE id_produk=p_id;
 IF ROW_COUNT()=0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Produk tidak ditemukan atau harga sama';
 END IF;
END$$
DELIMITER ;

CALL SP_Tampil_Produk();
CALL SP_Tambah_Produk('PRD011','Charger Anker 30W','Aksesoris',350000,20);
CALL SP_Ubah_Harga('PRD011',375000);
SELECT * FROM produk WHERE id_produk='PRD011';

-- 7. TRANSAKSI - SKENARIO A: transaksi sukses
START TRANSACTION;
INSERT INTO penjualan(id_penjualan,tanggal,id_pelanggan,id_pegawai,total_harga,diskon,total_bayar)
VALUES('TRX005',NOW(),'PLG005','PGW002',0,0,0);
INSERT INTO detail_penjualan(id_penjualan,id_produk,jumlah,harga_satuan,subtotal)
VALUES('TRX005','PRD001',1,14500000,14500000),
      ('TRX005','PRD002',2,250000,500000);
COMMIT;
SELECT * FROM penjualan WHERE id_penjualan='TRX005';
SELECT * FROM detail_penjualan WHERE id_penjualan='TRX005';
SELECT id_produk,nama_produk,stok FROM produk WHERE id_produk IN('PRD001','PRD002');
SELECT * FROM log_stok WHERE keterangan LIKE '%TRX005%';

-- SKENARIO B: uji gagal karena stok kurang.
-- Jalankan perintah berikut SATU PER SATU. Setelah error trigger, jalankan ROLLBACK.
-- START TRANSACTION;
-- INSERT INTO penjualan VALUES('TRX006',NOW(),'PLG001','PGW002',0,0,0);
-- INSERT INTO detail_penjualan(id_penjualan,id_produk,jumlah,harga_satuan,subtotal)
-- VALUES('TRX006','PRD006',99,8500000,841500000);
-- ROLLBACK;

-- SKENARIO C: SAVEPOINT, rollback sebagian, lalu COMMIT.
START TRANSACTION;
INSERT INTO penjualan(id_penjualan,tanggal,id_pelanggan,id_pegawai,total_harga,diskon,total_bayar)
VALUES('TRX007',NOW(),'PLG002','PGW002',0,0,0);
SAVEPOINT sebelum_detail;
INSERT INTO detail_penjualan(id_penjualan,id_produk,jumlah,harga_satuan,subtotal)
VALUES('TRX007','PRD002',1,250000,250000);
ROLLBACK TO SAVEPOINT sebelum_detail;
RELEASE SAVEPOINT sebelum_detail;
DELETE FROM penjualan WHERE id_penjualan='TRX007';
COMMIT;
SELECT * FROM penjualan WHERE id_penjualan IN('TRX005','TRX006','TRX007');

-- 8. PENGUJIAN TRIGGER VALID DAN TIDAK VALID
START TRANSACTION;
INSERT INTO penjualan(id_penjualan,tanggal,id_pelanggan,id_pegawai,total_harga,diskon,total_bayar)
VALUES('TRXTEST1',NOW(),'PLG001','PGW002',0,0,0);
INSERT INTO detail_penjualan(id_penjualan,id_produk,jumlah,harga_satuan,subtotal)
VALUES('TRXTEST1','PRD002',2,250000,500000);
SELECT * FROM penjualan WHERE id_penjualan='TRXTEST1';
SELECT * FROM produk WHERE id_produk='PRD002';
SELECT * FROM log_stok WHERE keterangan LIKE '%TRXTEST1%';
ROLLBACK;

-- Pengujian berikut harus ditolak. Jalankan satu per satu setelah membuat
-- header transaksi uji bila diperlukan.
-- Jumlah nol:
-- INSERT INTO detail_penjualan(id_penjualan,id_produk,jumlah,harga_satuan,subtotal)
-- VALUES('TRX005','PRD002',0,250000,0);
-- Jumlah negatif:
-- INSERT INTO detail_penjualan(id_penjualan,id_produk,jumlah,harga_satuan,subtotal)
-- VALUES('TRX005','PRD002',-1,250000,-250000);
-- Stok melebihi persediaan:
-- INSERT INTO detail_penjualan(id_penjualan,id_produk,jumlah,harga_satuan,subtotal)
-- VALUES('TRX005','PRD006',99,8500000,841500000);
-- Produk tidak terdaftar (ditolak foreign key):
-- INSERT INTO detail_penjualan(id_penjualan,id_produk,jumlah,harga_satuan,subtotal)
-- VALUES('TRX005','PRD999',1,100000,100000);

-- 9. VIEW
CREATE OR REPLACE VIEW View_Produk AS
SELECT id_produk,nama_produk,kategori,harga,stok FROM produk;

CREATE OR REPLACE VIEW View_Transaksi AS
SELECT p.id_penjualan,p.tanggal,pl.nama_pelanggan,pg.nama_pegawai,
 p.total_harga,p.diskon,p.total_bayar
FROM penjualan p
JOIN pelanggan pl ON p.id_pelanggan=pl.id_pelanggan
JOIN pegawai pg ON p.id_pegawai=pg.id_pegawai;

CREATE OR REPLACE VIEW View_Laporan_Penjualan AS
SELECT DATE_FORMAT(tanggal,'%Y-%m') AS periode,
 COUNT(*) AS jumlah_transaksi,
 SUM(total_harga) AS total_penjualan,
 SUM(diskon) AS total_diskon,
 SUM(total_bayar) AS total_pendapatan
FROM penjualan GROUP BY DATE_FORMAT(tanggal,'%Y-%m');

CREATE OR REPLACE VIEW View_Stok_Rendah AS
SELECT id_produk,nama_produk,kategori,stok FROM produk WHERE stok<5;

CREATE OR REPLACE ALGORITHM=MERGE VIEW View_Produk_Aksesoris AS
SELECT id_produk,nama_produk,kategori,harga,stok FROM produk
WHERE kategori='Aksesoris' WITH CASCADED CHECK OPTION;

SELECT * FROM View_Produk;
SELECT * FROM View_Transaksi;
SELECT * FROM View_Laporan_Penjualan;
SELECT * FROM View_Stok_Rendah;

-- CHECK OPTION: baris ini berhasil karena kategori Aksesoris.
INSERT INTO View_Produk_Aksesoris
(id_produk,nama_produk,kategori,harga,stok)
VALUES('PRD012','USB Hub 4 Port','Aksesoris',150000,10);
SELECT * FROM View_Produk_Aksesoris;

-- Uji ini harus ditolak jika dijalankan (kategori bukan Aksesoris).
-- INSERT INTO View_Produk_Aksesoris
-- (id_produk,nama_produk,kategori,harga,stok)
-- VALUES('PRD013','Monitor Mini','Monitor',500000,5);

-- 10. PEMERIKSAAN HASIL / BUKTI SCREENSHOT
SELECT * FROM produk ORDER BY id_produk;
SELECT * FROM View_Transaksi ORDER BY tanggal;
SELECT * FROM View_Laporan_Penjualan;
SELECT * FROM View_Stok_Rendah;
SELECT * FROM log_stok ORDER BY id_log;
SHOW INDEX FROM produk;
SHOW INDEX FROM penjualan;
SHOW PROCEDURE STATUS WHERE Db='electromart';
SHOW FUNCTION STATUS WHERE Db='electromart';
SHOW TRIGGERS FROM electromart;
SHOW FULL TABLES IN electromart WHERE TABLE_TYPE='VIEW';

-- 11. PERINTAH DROP UNTUK BUKTI PENGHAPUSAN (jalankan paling akhir)
-- DROP PROCEDURE IF EXISTS SP_Tambah_Produk;
-- DROP VIEW IF EXISTS View_Produk_Aksesoris;

USE electromart;

CREATE OR REPLACE VIEW View_Produk AS
SELECT id_produk, nama_produk, kategori, harga, stok
FROM produk;

CREATE OR REPLACE VIEW View_Transaksi AS
SELECT
    p.id_penjualan,
    p.tanggal,
    pl.nama_pelanggan,
    pg.nama_pegawai,
    p.total_harga,
    p.diskon,
    p.total_bayar
FROM penjualan p
JOIN pelanggan pl
    ON p.id_pelanggan = pl.id_pelanggan
JOIN pegawai pg
    ON p.id_pegawai = pg.id_pegawai;

CREATE OR REPLACE VIEW View_Laporan_Penjualan AS
SELECT
    DATE_FORMAT(tanggal, '%Y-%m') AS periode,
    COUNT(*) AS jumlah_transaksi,
    SUM(total_harga) AS total_penjualan,
    SUM(diskon) AS total_diskon,
    SUM(total_bayar) AS total_pendapatan
FROM penjualan
GROUP BY DATE_FORMAT(tanggal, '%Y-%m');

CREATE OR REPLACE VIEW View_Stok_Rendah AS
SELECT id_produk, nama_produk, kategori, stok
FROM produk
WHERE stok < 5;

SHOW FULL TABLES IN electromart
WHERE TABLE_TYPE = 'VIEW';

SELECT * FROM View_Transaksi ORDER BY tanggal;