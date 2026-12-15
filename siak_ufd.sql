-- ==========================================================
-- SKEMA BASIS DATA: SISTEM INFORMASI AKADEMIK (SIAK UFD)
-- Disesuaikan dari ERD, Relasi Tabel, dan DFD (Level 0 & 1)
-- ==========================================================

DROP DATABASE IF EXISTS siak_ufd;
CREATE DATABASE siak_ufd CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE siak_ufd;

-- 1. TABEL BAK (Biro Administrasi Akademik & Kemahasiswaan)
CREATE TABLE bak (
    id_bak VARCHAR(20) PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    pegawai VARCHAR(100) NOT NULL,
    no_telepon VARCHAR(20),
    alamat TEXT
) ENGINE=InnoDB;

-- 2. TABEL PRODI (Program Studi)
CREATE TABLE prodi (
    kode_prodi VARCHAR(20) PRIMARY KEY,
    nama_prodi VARCHAR(100) NOT NULL,
    sk_terbentuknya_prodi VARCHAR(100),
    id_bak VARCHAR(20) NOT NULL,
    CONSTRAINT fk_prodi_bak FOREIGN KEY (id_bak) REFERENCES bak(id_bak) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 3. TABEL DOSEN
CREATE TABLE dosen (
    kode_dosen VARCHAR(20) PRIMARY KEY,
    nip VARCHAR(30) UNIQUE NOT NULL,
    nama VARCHAR(100) NOT NULL,
    no_telepon VARCHAR(20),
    alamat TEXT,
    kode_prodi VARCHAR(20) NOT NULL,
    CONSTRAINT fk_dosen_prodi FOREIGN KEY (kode_prodi) REFERENCES prodi(kode_prodi) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 4. TABEL MAHASISWA
CREATE TABLE mahasiswa (
    nim VARCHAR(25) PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    alamat TEXT,
    no_telepon VARCHAR(20),
    angkatan VARCHAR(10),
    kode_prodi VARCHAR(20) NOT NULL,
    CONSTRAINT fk_mahasiswa_prodi FOREIGN KEY (kode_prodi) REFERENCES prodi(kode_prodi) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 5. TABEL MATA KULIAH
CREATE TABLE mata_kuliah (
    kode_mtk VARCHAR(20) PRIMARY KEY,
    nama_mtk VARCHAR(100) NOT NULL,
    sks INT NOT NULL CHECK (sks > 0),
    semester INT NOT NULL CHECK (semester > 0),
    kode_prodi VARCHAR(20) NOT NULL,
    CONSTRAINT fk_matakuliah_prodi FOREIGN KEY (kode_prodi) REFERENCES prodi(kode_prodi) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 6. TABEL JADWAL / PENGAMPU (Relasi Dosen Mengampu Mata Kuliah - Sesuai ERD N:N)
CREATE TABLE jadwal_pengampu (
    id_jadwal INT AUTO_INCREMENT PRIMARY KEY,
    kode_mtk VARCHAR(20) NOT NULL,
    kode_dosen VARCHAR(20) NOT NULL,
    tahun_ajaran_semester VARCHAR(20) NOT NULL, -- e.g. "2024/2025-1"
    kelas VARCHAR(10) DEFAULT 'A',
    hari VARCHAR(15),
    jam_mulai TIME,
    jam_selesai TIME,
    ruang VARCHAR(30),
    CONSTRAINT fk_jadwal_mtk FOREIGN KEY (kode_mtk) REFERENCES mata_kuliah(kode_mtk) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_jadwal_dosen FOREIGN KEY (kode_dosen) REFERENCES dosen(kode_dosen) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 7. TABEL FRS / KRS & HASIL STUDI (Data Store D3 & D6 pada DFD)
CREATE TABLE frs (
    id_frs INT AUTO_INCREMENT PRIMARY KEY,
    nim VARCHAR(25) NOT NULL,
    id_jadwal INT NOT NULL,
    tahun_ajaran_semester VARCHAR(20) NOT NULL,
    status_frs ENUM('Draf', 'Diajukan', 'Disetujui', 'Ditolak') DEFAULT 'Draf',
    -- Komponen Evaluasi & Nilai (Input oleh Dosen, Validasi oleh Operator BAK)
    absen FLOAT DEFAULT 0.0 CHECK (absen >= 0 AND absen <= 100),
    attitude FLOAT DEFAULT 0.0 CHECK (attitude >= 0 AND attitude <= 100),
    quiz FLOAT DEFAULT 0.0 CHECK (quiz >= 0 AND quiz <= 100),
    tugas FLOAT DEFAULT 0.0 CHECK (tugas >= 0 AND tugas <= 100),
    uts FLOAT DEFAULT 0.0 CHECK (uts >= 0 AND uts <= 100),
    uas FLOAT DEFAULT 0.0 CHECK (uas >= 0 AND uas <= 100),
    nilai_akhir FLOAT DEFAULT 0.0 CHECK (nilai_akhir >= 0 AND nilai_akhir <= 100),
    nilai_huruf VARCHAR(2) DEFAULT 'E', -- A, B+, B, C+, C, D, E
    status_publish BOOLEAN DEFAULT FALSE, -- Proses 4.0 Publikasi Nilai
    CONSTRAINT fk_frs_mahasiswa FOREIGN KEY (nim) REFERENCES mahasiswa(nim) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_frs_jadwal FOREIGN KEY (id_jadwal) REFERENCES jadwal_pengampu(id_jadwal) ON UPDATE CASCADE ON DELETE RESTRICT,
    UNIQUE KEY uq_nim_jadwal (nim, id_jadwal)
) ENGINE=InnoDB;

-- 8. TABEL PENGGUNA (Data Store D1 Pengguna & Aktor Sistem)
CREATE TABLE pengguna (
    id_user INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('Admin IT', 'Operator BAK', 'Dosen', 'Mahasiswa') NOT NULL,
    ref_id VARCHAR(30), -- Menghubungkan ke nim / kode_dosen / id_bak
    status_aktif BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 9. TABEL LOG SISTEM (Data Store D7 & Proses 8.0 Gangguan IT)
CREATE TABLE log_sistem (
    id_log BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_user INT NULL,
    aktivitas VARCHAR(255) NOT NULL,
    level ENUM('INFO', 'WARNING', 'ERROR') DEFAULT 'INFO',
    keterangan TEXT,
    waktu TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(45),
    CONSTRAINT fk_log_pengguna FOREIGN KEY (id_user) REFERENCES pengguna(id_user) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ==========================================================
-- DATA CONTOH (SEED DATA)
-- ==========================================================

-- 1. Insert Data BAK
INSERT INTO bak (id_bak, nama, pegawai, no_telepon, alamat)
VALUES ('BAK-01', 'Biro Administrasi Akademik UFD', 'Budi Santoso, S.Kom.', '021-77889900', 'Gedung Rektorat Lt. 1, Kampus UFD');

-- 2. Insert Data Prodi
INSERT INTO prodi (kode_prodi, nama_prodi, sk_terbentuknya_prodi, id_bak)
VALUES 
('TI', 'Teknik Informatika', 'SK-MENDIKBUD-2015-TI-01', 'BAK-01'),
('SI', 'Sistem Informasi', 'SK-MENDIKBUD-2016-SI-02', 'BAK-01');

-- 3. Insert Data Dosen
INSERT INTO dosen (kode_dosen, nip, nama, no_telepon, alamat, kode_prodi)
VALUES 
('DSN-001', '198501152010121001', 'Dr. Ir. Hendra Wijaya, M.T.', '081234567891', 'Jl. Merdeka No. 10, Jakarta', 'TI'),
('DSN-002', '198807212015042002', 'Siti Rahmawati, S.Kom., M.Cs.', '081234567892', 'Jl. Kenanga No. 4, Tangerang', 'TI'),
('DSN-003', '199003102018011003', 'Fajar Pratama, M.Kom.', '081234567893', 'Jl. Melati No. 8, Depok', 'SI');

-- 4. Insert Data Mahasiswa
INSERT INTO mahasiswa (nim, nama, alamat, no_telepon, angkatan, kode_prodi)
VALUES 
('2024001', 'Ahmad Farhan', 'Jl. Cempaka No. 12, Bekasi', '085711223344', '2024', 'TI'),
('2024002', 'Annisa Putri', 'Jl. Dahlia No. 5, Bogor', '085711223355', '2024', 'TI'),
('2024003', 'Rizky Ramadhan', 'Jl. Mawar No. 19, Depok', '085711223366', '2024', 'SI');

-- 5. Insert Data Mata Kuliah
INSERT INTO mata_kuliah (kode_mtk, nama_mtk, sks, semester, kode_prodi)
VALUES 
('TI101', 'Basis Data', 3, 3, 'TI'),
('TI102', 'Pemrograman Web', 3, 3, 'TI'),
('TI103', 'Algoritma & Struktur Data', 4, 1, 'TI'),
('SI101', 'Analisis & Perancangan Sistem', 3, 3, 'SI');

-- 6. Insert Data Jadwal Pengampu (Relasi Dosen Mengampu Mata Kuliah)
INSERT INTO jadwal_pengampu (id_jadwal, kode_mtk, kode_dosen, tahun_ajaran_semester, kelas, hari, jam_mulai, jam_selesai, ruang)
VALUES 
(1, 'TI101', 'DSN-001', '2024/2025-1', 'A', 'Senin', '08:00:00', '10:30:00', 'Lab Komputer 1'),
(2, 'TI102', 'DSN-002', '2024/2025-1', 'A', 'Selasa', '10:30:00', '13:00:00', 'Lab Komputer 2'),
(3, 'SI101', 'DSN-003', '2024/2025-1', 'A', 'Rabu', '08:00:00', '10:30:00', 'Ruang Teori 301');

-- 7. Insert Data FRS / Nilai Mahasiswa
INSERT INTO frs (id_frs, nim, id_jadwal, tahun_ajaran_semester, status_frs, absen, attitude, quiz, tugas, uts, uas, nilai_akhir, nilai_huruf, status_publish)
VALUES 
(1, '2024001', 1, '2024/2025-1', 'Disetujui', 95.0, 90.0, 85.0, 88.0, 82.0, 86.0, 86.5, 'A', TRUE),
(2, '2024001', 2, '2024/2025-1', 'Disetujui', 90.0, 88.0, 80.0, 85.0, 78.0, 80.0, 82.0, 'B+', TRUE),
(3, '2024002', 1, '2024/2025-1', 'Disetujui', 85.0, 85.0, 75.0, 80.0, 70.0, 75.0, 76.0, 'B', FALSE);

-- 8. Insert Data Akun Pengguna
INSERT INTO pengguna (username, password_hash, role, ref_id)
VALUES 
('admin_it', '$2y$10$e7V/41WnK6N3r9Yg1jQ5qee3s/8x1K1FjG.f8n7QjS5j9W.5Y3t.W', 'Admin IT', 'IT-001'),
('operator_bak', '$2y$10$e7V/41WnK6N3r9Yg1jQ5qee3s/8x1K1FjG.f8n7QjS5j9W.5Y3t.W', 'Operator BAK', 'BAK-01'),
('hendra_wijaya', '$2y$10$e7V/41WnK6N3r9Yg1jQ5qee3s/8x1K1FjG.f8n7QjS5j9W.5Y3t.W', 'Dosen', 'DSN-001'),
('2024001', '$2y$10$e7V/41WnK6N3r9Yg1jQ5qee3s/8x1K1FjG.f8n7QjS5j9W.5Y3t.W', 'Mahasiswa', '2024001');

-- 9. Insert Log Sistem
INSERT INTO log_sistem (id_user, aktivitas, level, keterangan, ip_address)
VALUES 
(2, 'Validasi Nilai FRS', 'INFO', 'Operator BAK memvalidasi draf nilai mata kuliah TI101', '192.168.1.10'),
(3, 'Input Nilai Mahasiswa', 'INFO', 'Dosen menginput nilai akhir untuk mahasiswa 2024001', '192.168.1.45');

