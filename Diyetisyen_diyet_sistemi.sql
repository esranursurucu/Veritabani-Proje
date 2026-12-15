CREATE DATABASE IF NOT EXISTS diyet_takip;
USE diyet_takip;

CREATE TABLE diyetisyen (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ad VARCHAR(50) NOT NULL,
    soyad VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    telefon VARCHAR(20),
    sifre VARCHAR(255) NOT NULL
);

CREATE TABLE musteri (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ad VARCHAR(50) NOT NULL,
    soyad VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    telefon VARCHAR(20),
    dogum_tarihi DATE,
    cinsiyet ENUM('Erkek','Kadın'),
    boy_cm INT,
    kilo_kg DECIMAL(5,2),
    diyetisyen_id INT,
    FOREIGN KEY (diyetisyen_id) REFERENCES diyetisyen(id) ON DELETE SET NULL
);

CREATE TABLE diyet_plani (
    id INT AUTO_INCREMENT PRIMARY KEY,
    musteri_id INT NOT NULL,
    baslangic_tarihi DATE NOT NULL,
    bitis_tarihi DATE,
    aciklama TEXT,
    FOREIGN KEY (musteri_id) REFERENCES musteri(id) ON DELETE CASCADE
);

CREATE TABLE ogun (
    id INT AUTO_INCREMENT PRIMARY KEY,
    diyet_plani_id INT NOT NULL,
    tarih DATE NOT NULL,
    ogun_turu ENUM('Kahvaltı','Öğle','Akşam','Ara Öğün') NOT NULL,
    icerik TEXT,
    kalori INT,
    FOREIGN KEY (diyet_plani_id) REFERENCES diyet_plani(id) ON DELETE CASCADE
);

CREATE TABLE olcumler (
    id INT AUTO_INCREMENT PRIMARY KEY,
    musteri_id INT NOT NULL,
    tarih DATE NOT NULL,
    kilo_kg DECIMAL(5,2),
    yag_orani DECIMAL(5,2),
    kas_orani DECIMAL(5,2),
    FOREIGN KEY (musteri_id) REFERENCES musteri(id) ON DELETE CASCADE
);

CREATE TABLE geribildirim (
    id INT AUTO_INCREMENT PRIMARY KEY,
    musteri_id INT NOT NULL,
    diyetisyen_id INT NOT NULL,
    tarih DATE NOT NULL,
    yorum TEXT,
    FOREIGN KEY (musteri_id) REFERENCES musteri(id) ON DELETE CASCADE,
    FOREIGN KEY (diyetisyen_id) REFERENCES diyetisyen(id) ON DELETE CASCADE
);

CREATE TABLE log_kayitlari (
    id INT AUTO_INCREMENT PRIMARY KEY,
    mesaj TEXT NOT NULL,
    zaman DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //

CREATE TRIGGER trg_musteri_ekle
AFTER INSERT ON musteri
FOR EACH ROW
BEGIN
    INSERT INTO log_kayitlari (mesaj)
    VALUES (CONCAT('Yeni müşteri kaydı: ', NEW.ad, ' ', NEW.soyad));
END //

CREATE TRIGGER trg_diyet_plani_ekle
AFTER INSERT ON diyet_plani
FOR EACH ROW
BEGIN
    INSERT INTO log_kayitlari (mesaj)
    VALUES (CONCAT('Diyet planı oluşturuldu - Plan ID: ', NEW.id, ', Müşteri ID: ', NEW.musteri_id));
END //

CREATE TRIGGER trg_olcum_ekle
AFTER INSERT ON olcumler
FOR EACH ROW
BEGIN
    INSERT INTO log_kayitlari (mesaj)
    VALUES (CONCAT('Ölçüm eklendi - Müşteri ID: ', NEW.musteri_id, ', Kilo: ', NEW.kilo_kg, ' kg'));
END //

CREATE PROCEDURE sp_musteri_gunluk_kalori(IN p_musteri_id INT)
BEGIN
    SELECT 
        m.ad,
        m.soyad,
        o.tarih,
        SUM(o.kalori) AS toplam_kalori
    FROM ogun o
    JOIN diyet_plani dp ON o.diyet_plani_id = dp.id
    JOIN musteri m ON dp.musteri_id = m.id
    WHERE m.id = p_musteri_id
    GROUP BY m.ad, m.soyad, o.tarih
    ORDER BY o.tarih;
END //

DELIMITER ;

CREATE OR REPLACE VIEW vw_musteri_ozet AS
SELECT 
    m.id AS musteri_id,
    CONCAT(m.ad, ' ', m.soyad) AS musteri_ad_soyad,
    CONCAT(d.ad, ' ', d.soyad) AS diyetisyen_ad_soyad,
    m.boy_cm,
    m.kilo_kg AS kayit_kilosu,
    COUNT(DISTINCT dp.id) AS toplam_plan_sayisi,
    COUNT(DISTINCT o.id) AS toplam_olcum_sayisi
FROM musteri m
LEFT JOIN diyetisyen d ON m.diyetisyen_id = d.id
LEFT JOIN diyet_plani dp ON m.id = dp.musteri_id
LEFT JOIN olcumler o ON m.id = o.musteri_id
GROUP BY m.id, m.ad, m.soyad, d.ad, d.soyad, m.boy_cm, m.kilo_kg;

INSERT INTO diyetisyen (ad, soyad, email, telefon, sifre) VALUES
('Sultan', 'Tekercioğlu', 'sultan.tkrcglu@example.com', '05551234567', 'sifre123'),
('Esranur', 'Sürücü', 'esra.src@example.com', '05559876543', 'sifre456'),
('Ferat', 'Kılın', 'ferat.kln@example.com', '05557654321', 'sifre789');

INSERT INTO musteri (ad, soyad, email, telefon, dogum_tarihi, cinsiyet, boy_cm, kilo_kg, diyetisyen_id) VALUES
('İsmail', 'Aksan', 'ismail.aksn@example.com', '05321234567', '1985-03-20', 'Erkek', 175, 80.50, 1),
('Emirhan', 'Emir', 'emirhan.emr@example.com', '05329876543', '1992-11-15', 'Erkek', 180, 75.00, 2),
('Ayşe', 'Kara', 'ayse.kara@example.com', '05328765432', '1990-07-05', 'Kadın', 165, 65.00, 1),
('Murat', 'Şahin', 'murat.sahin@example.com', '05327654321', '1988-01-12', 'Erkek', 170, 78.00, 3),
('Fatma', 'Yıldız', 'fatma.yildiz@example.com', '05326543210', '1995-09-25', 'Kadın', 160, 62.00, 2);

INSERT INTO diyet_plani (musteri_id, baslangic_tarihi, bitis_tarihi, aciklama) VALUES
(1, '2025-05-01', '2025-06-01', 'Kilo verme programı, düşük karbonhidrat.'),
(2, '2025-04-15', '2025-05-15', 'Kas kazanımı için protein ağırlıklı.'),
(3, '2025-05-10', '2025-06-10', 'Dengeli diyet, ara öğünlerle destekli.'),
(4, '2025-03-20', '2025-04-20', 'Yağ oranını azaltmaya yönelik.'),
(5, '2025-05-05', '2025-06-05', 'Enerji artırıcı ve hafif diyet.');

INSERT INTO ogun (diyet_plani_id, tarih, ogun_turu, icerik, kalori) VALUES
(1, '2025-05-02', 'Kahvaltı', 'Yumurta, tam buğday ekmeği, yeşillik', 350),
(1, '2025-05-02', 'Öğle', 'Izgara tavuk, sebze yemeği, salata', 550),
(2, '2025-04-16', 'Akşam', 'Izgara somon, brokoli, kinoa', 600),
(3, '2025-05-11', 'Ara Öğün', 'Badem ve yoğurt', 200),
(4, '2025-03-21', 'Öğle', 'Mercimek çorbası, tam buğday ekmeği', 400),
(5, '2025-05-06', 'Kahvaltı', 'Yulaf ezmesi, süt, meyve', 300);

INSERT INTO olcumler (musteri_id, tarih, kilo_kg, yag_orani, kas_orani) VALUES
(1, '2025-05-01', 80.50, 25.00, 30.00),
(1, '2025-05-15', 78.00, 23.50, 31.00),
(2, '2025-04-15', 75.00, 20.00, 35.00),
(3, '2025-05-10', 65.00, 22.00, 28.00),
(4, '2025-03-20', 78.00, 26.50, 29.00),
(5, '2025-05-05', 62.00, 24.00, 27.00);

INSERT INTO geribildirim (musteri_id, diyetisyen_id, tarih, yorum) VALUES
(1, 1, '2025-05-15', 'Program çok faydalı oldu, teşekkür ederim.'),
(2, 2, '2025-04-30', 'Kas kütlesinde artış gözlemledim.'),
(3, 1, '2025-05-20', 'Diyet programı dengeliydi, ara öğünler iyi geldi.'),
(4, 3, '2025-04-01', 'Yağ oranımda azalma başladı.'),
(5, 2, '2025-05-20', 'Enerji seviyem arttı, öneriler için teşekkürler.');

SELECT * FROM vw_musteri_ozet;

CALL sp_musteri_gunluk_kalori(1);

SELECT 
    o.tarih, o.kilo_kg, o.yag_orani, o.kas_orani
FROM olcumler o
JOIN musteri m ON o.musteri_id = m.id
WHERE m.ad = 'İsmail' AND m.soyad = 'Aksan'
ORDER BY o.tarih;

SELECT 
    d.ad, d.soyad, COUNT(m.id) AS musteri_sayisi
FROM diyetisyen d
LEFT JOIN musteri m ON d.id = m.diyetisyen_id
GROUP BY d.id, d.ad, d.soyad;

SELECT * 
FROM log_kayitlari 
ORDER BY id DESC 
LIMIT 10;
