CREATE SCHEMA IF NOT EXISTS AZKASYS AUTHORIZATION postgres;
SET search_path = AZKASYS, public;

CREATE TABLE IF NOT EXISTS mahasiswa (
    nim VARCHAR(12) PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    jurusan VARCHAR(100) DEFAULT 'Teknik Informatika',
    angkatan INT CHECK (angkatan BETWEEN 2018 AND 2026),
    email VARCHAR(150) UNIQUE NOT NULL,
    status VARCHAR(20) DEFAULT 'Aktif' CHECK (status IN ('Aktif','Cuti','Lulus'))
);

CREATE TABLE IF NOT EXISTS aktivitas_log (
    id SERIAL PRIMARY KEY,
    waktu TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deskripsi TEXT
);

CREATE OR REPLACE FUNCTION log_insert_mahasiswa() RETURNS trigger AS $$
BEGIN
    INSERT INTO aktivitas_log(deskripsi)
    VALUES (CONCAT('Data mahasiswa baru: ', NEW.nama, ' (', NEW.nim, ') ditambahkan.'));
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER t_log_mahasiswa
AFTER INSERT ON mahasiswa
FOR EACH ROW EXECUTE FUNCTION log_insert_mahasiswa();

INSERT INTO mahasiswa (nim, nama, jurusan, angkatan, email, status)
VALUES 
('13521131', 'Azka Assetya Defano', 'Teknik Informatika', 2023, 'azka@student.utm.ac.id', 'Aktif'),
('13521132', 'Raisa Anindya', 'Teknik Informatika', 2022, 'raisa@utm.ac.id', 'Aktif'),
('13521133', 'Bima Raharjo', 'Sistem Informasi', 2024, 'bima@utm.ac.id', 'Cuti');

CREATE ROLE backend_dev WITH LOGIN PASSWORD 'azkadev';
CREATE ROLE bi_dev WITH LOGIN PASSWORD 'azkabi';
CREATE ROLE data_engineer WITH LOGIN PASSWORD 'azkadata';

GRANT CONNECT ON DATABASE azka_db TO backend_dev, bi_dev, data_engineer;
GRANT USAGE ON SCHEMA AZKASYS TO backend_dev, bi_dev, data_engineer;

GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA AZKASYS TO backend_dev;

GRANT SELECT ON ALL TABLES IN SCHEMA AZKASYS TO bi_dev;

GRANT CREATE, ALL PRIVILEGES ON ALL TABLES IN SCHEMA AZKASYS TO data_engineer;

INSERT INTO aktivitas_log(deskripsi)
VALUES ('Database AZKASYS berhasil diinisialisasi otomatis oleh Docker Compose.');
