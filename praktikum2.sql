-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Apr 24, 2026 at 09:29 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `praktikum2`
--

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `AnalisisPerbandinganMahasiswa` (IN `nim1` VARCHAR(20), IN `nim2` VARCHAR(20))   BEGIN
    -- [1] Deklarasi variabel lokal untuk menyimpan data sementara dari tabel
    DECLARE nama1, nama2 VARCHAR(100);
    DECLARE ipk1, ipk2 DECIMAL(3,2);
    DECLARE sks1, sks2 INT;
    DECLARE analisis_singkat TEXT;

    -- [2] Mengambil data mahasiswa pertama berdasarkan input nim1
    -- Hasilnya disimpan ke dalam variabel lokal (INTO)
    SELECT nama, ipk, sks INTO nama1, ipk1, sks1 FROM mahasiswa WHERE nim = nim1;
    
    -- [3] Mengambil data mahasiswa kedua berdasarkan input nim2
    SELECT nama, ipk, sks INTO nama2, ipk2, sks2 FROM mahasiswa WHERE nim = nim2;

    -- [4] Menampilkan ringkasan data kedua mahasiswa menggunakan UNION
    -- Ini mempermudah perbandingan visual data awal sebelum analisis
    SELECT nama1 AS Nama, ipk1 AS IPK, sks1 AS SKS, 'Mahasiswa A' AS Label
    UNION
    SELECT nama2 AS Nama, ipk2 AS IPK, sks2 AS SKS, 'Mahasiswa B' AS Label;

    -- [5] LOGIKA PERBANDINGAN UTAMA (Sesuai Instruksi Bagian D)
    -- Skenario 1: Jika IPK Mahasiswa 1 lebih tinggi
    IF ipk1 > ipk2 THEN
        SET analisis_singkat = CONCAT('Analisis: ', nama1, ' unggul karena memiliki indeks prestasi (', ipk1, ') yang lebih tinggi dibanding ', nama2, '.');
        SELECT CONCAT('Mahasiswa ', nama1, ' memiliki performa akademik lebih baik.') AS Kesimpulan, analisis_singkat AS Analisis;
        
    -- Skenario 2: Jika IPK Mahasiswa 2 lebih tinggi
    ELSEIF ipk2 > ipk1 THEN
        SET analisis_singkat = CONCAT('Analisis: ', nama2, ' memiliki performa lebih baik karena pencapaian IPK (', ipk2, ') melampaui ', nama1, '.');
        SELECT CONCAT('Mahasiswa ', nama2, ' memiliki performa akademik lebih baik.') AS Kesimpulan, analisis_singkat AS Analisis;
        
    -- Skenario 3: Jika nilai IPK sama, maka jumlah SKS menjadi penentu (TIE BREAKER)
    ELSE
        -- Sub-skenario: IPK Sama, tapi SKS Mahasiswa 1 lebih tinggi
        IF sks1 > sks2 THEN
            SET analisis_singkat = CONCAT('Analisis: Meskipun IPK sama (', ipk1, '), ', nama1, ' lebih baik karena beban SKS (', sks1, ') lebih banyak.');
            SELECT CONCAT('Mahasiswa ', nama1, ' menang di jumlah SKS.') AS Kesimpulan, analisis_singkat AS Analisis;
            
        -- Sub-skenario: IPK Sama, tapi SKS Mahasiswa 2 lebih tinggi
        ELSEIF sks2 > sks1 THEN
            SET analisis_singkat = CONCAT('Analisis: IPK identik, namun ', nama2, ' unggul produktivitas dengan total ', sks2, ' SKS.');
            SELECT CONCAT('Mahasiswa ', nama2, ' menang di jumlah SKS.') AS Kesimpulan, analisis_singkat AS Analisis;
            
        -- Sub-skenario: Keduanya benar-benar sama (IPK & SKS identik)
        ELSE
            SET analisis_singkat = 'Analisis: Performa akademik identik (IPK dan SKS sama persis).';
            SELECT 'Hasil Seimbang' AS Kesimpulan, analisis_singkat AS Analisis;
        END IF;
    END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `Cek_mahasiswa` (IN `input_nim` VARCHAR(20))   BEGIN
    -- Deklarasi Variabel Identitas & Akademik
    DECLARE v_nama VARCHAR(100);
    DECLARE v_nim VARCHAR(20);
    DECLARE v_semester INT;
    DECLARE v_prodi VARCHAR(50);
    DECLARE v_sks INT;
    DECLARE v_ipk DECIMAL(3,2);
    DECLARE v_status_bayar VARCHAR(20);
    
    -- Perbaikan: MySQL tidak mendukung keyword CONSTANT dalam DECLARE
    DECLARE KAMPUS VARCHAR(100) DEFAULT 'Universitas Mega Buana Palopo'; -- [cite: 60]

    -- Variabel Hasil Kategori
    DECLARE v_validasi VARCHAR(20);
    DECLARE v_beban VARCHAR(20);
    DECLARE v_performa VARCHAR(20);

    -- Mengambil data dari tabel mahasiswa berdasarkan NIM
    SELECT nama, nim, semester, prodi, sks, ipk, status_bayar 
      INTO v_nama, v_nim, v_semester, v_prodi, v_sks, v_ipk, v_status_bayar
    FROM mahasiswa WHERE nim = input_nim;

    -- LOGIKA VALIDASI DATA [cite: 74, 75, 76, 78, 79]
    IF v_status_bayar = 'LUNAS' AND v_semester > 0 AND v_sks > 0 THEN
        SET v_validasi = 'Valid';
    ELSE
        SET v_validasi = 'Tidak Valid';
    END IF;

    -- LOGIKA KATEGORI BEBAN STUDI [cite: 80, 81, 82, 83]
    IF v_sks BETWEEN 1 AND 12 THEN SET v_beban = 'Ringan';
    ELSEIF v_sks BETWEEN 13 AND 18 THEN SET v_beban = 'Sedang';
    ELSEIF v_sks BETWEEN 19 AND 24 THEN SET v_beban = 'Padat';
    ELSE SET v_beban = 'Data Error';
    END IF;

    -- LOGIKA KATEGORI PERFORMA [cite: 84, 85, 86, 87, 88]
    IF v_ipk >= 3.50 THEN SET v_performa = 'Sangat Baik';
    ELSEIF v_ipk >= 3.00 THEN SET v_performa = 'Baik';
    ELSEIF v_ipk >= 2.50 THEN SET v_performa = 'Cukup';
    ELSE SET v_performa = 'Perlu Pembinaan';
    END IF;

    -- OUTPUT BAGIAN A (Identitas) [cite: 61]
    SELECT CONCAT('Mahasiswa ', v_nama, ' (', v_nim, ') dari Program Studi ', v_prodi, 
                  ' terdaftar di ', KAMPUS, ' pada semester ', v_semester, '.') AS Identitas_Mahasiswa;

    -- OUTPUT BAGIAN B (Validasi) [cite: 69]
    SELECT v_validasi AS Status_Data, v_beban AS Beban_Studi, v_performa AS Performa_Akademik;

    -- OUTPUT BAGIAN C (Ringkasan) [cite: 102]
    SELECT CONCAT('Mahasiswa ', v_nama, ' dengan NIM ', v_nim, ' dinyatakan ', 
                  IF(v_validasi='Valid', 'layak', 'tidak layak'), 
                  ' mengambil KRS. Beban studi berada pada kategori ', v_beban, 
                  ' dengan performa akademik ', v_performa, '.') AS Ringkasan_Kelayakan;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `mahasiswa`
--

CREATE TABLE `mahasiswa` (
  `nim` varchar(20) NOT NULL,
  `nama` varchar(100) DEFAULT NULL,
  `semester` int(11) DEFAULT NULL,
  `prodi` varchar(50) DEFAULT NULL,
  `sks` int(11) DEFAULT NULL,
  `ipk` decimal(3,2) DEFAULT NULL,
  `status_bayar` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `mahasiswa`
--

INSERT INTO `mahasiswa` (`nim`, `nama`, `semester`, `prodi`, `sks`, `ipk`, `status_bayar`) VALUES
('IK2411030', 'Zadly Baan', 4, 'Informatika', 20, 3.50, 'BELUM LUNAS'),
('IK2411044', 'Dimas Aprilino', 4, 'Informatika', 20, 3.80, 'LUNAS'),
('IK2411062', 'Jack Stiven', 4, 'Informatika', 0, 3.50, 'LUNAS');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `mahasiswa`
--
ALTER TABLE `mahasiswa`
  ADD PRIMARY KEY (`nim`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
