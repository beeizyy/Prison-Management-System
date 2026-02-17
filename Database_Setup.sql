-- =============================================
-- 1. BÖLÜM: ESKİ TABLOLARI VE ZİNCİRLERİ YOK ET
-- =============================================
-- Önce bütün bağlantıları koparıyoruz
DECLARE @sql NVARCHAR(MAX) = N'';
SELECT @sql += N'ALTER TABLE ' + QUOTENAME(OBJECT_SCHEMA_NAME(parent_object_id))
    + '.' + QUOTENAME(OBJECT_NAME(parent_object_id)) 
    + N' DROP CONSTRAINT ' + QUOTENAME(name) + N';' + CHAR(13)
FROM sys.foreign_keys;
IF @sql IS NOT NULL AND LEN(@sql) > 0 EXEC sp_executesql @sql;
GO 
-- GO komutu "Buraya kadar olanı yap ve bitir" der.

-- Şimdi tabloları siliyoruz (Hepsini temizleyelim)
DROP TABLE IF EXISTS WardGuards; DROP TABLE IF EXISTS OfficerEquipments; DROP TABLE IF EXISTS Prisoners;
DROP TABLE IF EXISTS Staffs; DROP TABLE IF EXISTS Users; DROP TABLE IF EXISTS Wards;
DROP TABLE IF EXISTS Cases; DROP TABLE IF EXISTS Inmates; DROP TABLE IF EXISTS Cells;
DROP TABLE IF EXISTS Equipments; DROP TABLE IF EXISTS Equipment; DROP TABLE IF EXISTS Visitors;
DROP TABLE IF EXISTS Staff; DROP TABLE IF EXISTS Visits; DROP TABLE IF EXISTS Transfer_Records;
DROP TABLE IF EXISTS Disiplin_Records; DROP TABLE IF EXISTS DAVALAR; DROP TABLE IF EXISTS INMATE;
DROP TABLE IF EXISTS CELL; DROP TABLE IF EXISTS EQUIPMENT; DROP TABLE IF EXISTS VISITOR;
DROP TABLE IF EXISTS STAFF; DROP TABLE IF EXISTS VISITS; DROP TABLE IF EXISTS TRANSFER_RECORDS;
DROP TABLE IF EXISTS DISIPLIN_RECORDS;
GO
-- Tablolar silindi, şimdi tertemiz bir sayfa açıyoruz.

-- =============================================
-- 2. BÖLÜM: YENİ TABLOLARI OLUŞTUR (DOĞRU SÜTUNLARLA)
-- =============================================

-- 1. PERSONEL
CREATE TABLE STAFF (
    Staff_ID INT PRIMARY KEY IDENTITY(1,1),
    Full_Name NVARCHAR(MAX),
    Role NVARCHAR(MAX),
    Hire_Date DATETIME
);

-- 2. HÜCRELER
CREATE TABLE CELL (
    Cell_ID INT PRIMARY KEY IDENTITY(1,1),
    Cell_Number NVARCHAR(MAX),
    Block_Name NVARCHAR(MAX),
    Capacity INT,
    Security_Level NVARCHAR(MAX),
    Staff_ID INT,
    FOREIGN KEY (Staff_ID) REFERENCES STAFF(Staff_ID)
);

-- 3. MAHKUMLAR (Admission_Date EKLENDİ!)
CREATE TABLE INMATE (
    Inmate_ID INT PRIMARY KEY IDENTITY(1,1),
    Full_Name NVARCHAR(MAX),
    Age INT,
    Date_of_Birth DATETIME,
    Admission_Date DATETIME, -- <-- İŞTE BU EKSİKTİ, ŞİMDİ VAR!
    Status NVARCHAR(MAX),
    Security_Level NVARCHAR(MAX),
    Cell_ID INT,
    FOREIGN KEY (Cell_ID) REFERENCES CELL(Cell_ID)
);

-- 4. DAVALAR (Case_ID DÜZELTİLDİ!)
CREATE TABLE DAVALAR (
    Case_ID INT PRIMARY KEY IDENTITY(1,1), -- <-- Dava_ID değil Case_ID yaptık
    Crime_Type NVARCHAR(MAX),
    Sentence_Length NVARCHAR(MAX),
    Court_Name NVARCHAR(MAX),
    Court_Date DATETIME,
    Case_Status NVARCHAR(MAX),
    Inmate_ID INT,
    FOREIGN KEY (Inmate_ID) REFERENCES INMATE(Inmate_ID)
);

-- 5. EKİPMANLAR
CREATE TABLE EQUIPMENT (
    Equipment_ID INT PRIMARY KEY IDENTITY(1,1),
    Item_Name NVARCHAR(MAX),
    Staff_ID INT,
    FOREIGN KEY (Staff_ID) REFERENCES STAFF(Staff_ID)
);

-- 6. ZİYARETÇİLER
CREATE TABLE VISITOR (
    Visitor_ID INT PRIMARY KEY IDENTITY(1,1),
    Full_Name NVARCHAR(MAX),
    Status NVARCHAR(MAX)
);

-- 7. ZİYARETLER
CREATE TABLE VISITS (
    Visit_ID INT PRIMARY KEY IDENTITY(1,1),
    Visit_Date DATETIME,
    Inmate_ID INT,
    Visitor_ID INT,
    FOREIGN KEY (Inmate_ID) REFERENCES INMATE(Inmate_ID),
    FOREIGN KEY (Visitor_ID) REFERENCES VISITOR(Visitor_ID)
);

-- 8. DİSİPLİN
CREATE TABLE DISIPLIN_RECORDS (
    Record_ID INT PRIMARY KEY IDENTITY(1,1),
    Violation_Type NVARCHAR(MAX),
    Violation_Date DATETIME,
    Sanction NVARCHAR(MAX),
    Location NVARCHAR(MAX),
    Inmate_ID INT,
    FOREIGN KEY (Inmate_ID) REFERENCES INMATE(Inmate_ID)
);

-- 9. TRANSFERLER
CREATE TABLE TRANSFER_RECORDS (
    Transfer_ID INT PRIMARY KEY IDENTITY(1,1),
    Transfer_Type NVARCHAR(MAX),
    Transfer_Date DATETIME,
    Target_Cell_ID INT,
    Inmate_ID INT,
    FOREIGN KEY (Inmate_ID) REFERENCES INMATE(Inmate_ID)
);
GO
-- Tablolar oluştu. SQL Server şimdi "Admission_Date" sütununu görüyor.
-- Artık veri ekleme kısmına geçebiliriz!

-- =============================================
-- 3. BÖLÜM: VERİLERİ DOLDUR
-- =============================================

INSERT INTO STAFF (Full_Name, Role, Hire_Date) VALUES 
('Saadettin Saran', 'Müdür', '2018-05-20'), ('Volkan Demirel', 'Baş Gardiyan', '2002-09-09'),
('Alex de Souza', 'Doktor', '2004-06-01'), ('Aykut Kocaman', 'İdari Amir', '2010-11-20'),
('Acun Ilıcalı', 'Teknisyen', '2015-08-14'), ('Cem Yılmaz', 'Psikolog', '2020-02-28'),
('Rıdvan Dilmen', 'Danışman', '2019-12-12'), ('Ferdi Kadıoğlu', 'Gardiyan', '2018-01-05'),
('Beyazıt Öztürk', 'Halkla İlişkiler', '2016-09-30'), ('Emre Belözoğlu', 'Disiplin Amiri', '2021-07-19'),
('Eda Erdem', 'Hemşire', '2008-04-23'), ('Jan Vesely', 'Güvenlik Görevlisi', '2011-11-11'),
('Fazıl Say', 'Müzik Öğretmeni', '2016-02-14'), ('Zeljko Obradovic', 'Spor Eğitmeni', '2013-03-03'),
('Lugano', 'Gardiyan', '2006-10-10'), ('Deivid de Souza', 'Aşçı', '2007-06-15'),
('Tuncay Şanlı', 'Gardiyan', '2003-01-01'), ('Mehmet Aurelio', 'Gardiyan', '2005-05-05'),
('Selçuk Yula', 'Arşiv Memuru', '2021-09-09'), ('Nejat İşler', 'Kütüphane Sorumlusu', '2022-01-20');

INSERT INTO CELL (Cell_Number, Block_Name, Capacity, Security_Level, Staff_ID) VALUES 
('A-101', 'A Blok', 4, 'Düşük', 2), ('A-102', 'A Blok', 4, 'Düşük', 8),
('A-103', 'A Blok', 4, 'Düşük', 17), ('A-104', 'A Blok', 4, 'Düşük', 18),
('A-105', 'A Blok', 4, 'Düşük', 2), ('B-201', 'B Blok', 2, 'Orta', 10),
('B-202', 'B Blok', 2, 'Orta', 10), ('B-203', 'B Blok', 2, 'Orta', 12),
('B-204', 'B Blok', 2, 'Orta', 15), ('B-205', 'B Blok', 2, 'Orta', 15),
('C-301', 'C Blok', 1, 'Yüksek', 2), ('C-302', 'C Blok', 1, 'Yüksek', 10),
('C-303', 'C Blok', 1, 'Yüksek', 12), ('C-304', 'C Blok', 1, 'Yüksek', 15),
('C-305', 'C Blok', 1, 'Yüksek', 2), ('D-401', 'D Blok', 10, 'Düşük', 8),
('D-402', 'D Blok', 10, 'Düşük', 17), ('D-403', 'D Blok', 10, 'Düşük', 18),
('E-501', 'Revir', 5, 'Düşük', 3), ('E-502', 'Tecrit', 1, 'Yüksek', 2);

INSERT INTO EQUIPMENT (Item_Name, Staff_ID) VALUES 
('Telsiz (Kaptan)', 2), ('Telsiz (Doktor)', 3), ('Anahtar Seti', 10),
('Kelepçe', 2), ('Kelepçe', 8), ('Kelepçe', 15),
('Jop', 2), ('Jop', 12), ('Jop', 17),
('Çelik Yelek', 12), ('Çelik Yelek', 15), ('İlk Yardım Çantası', 3), 
('Tansiyon Aleti', 11), ('Stetoskop', 3), ('Mutfak Bıçağı Seti', 16), 
('Dev Kazan', 16), ('Kepçe', 16), ('Piyano', 13), 
('Basketbol Topu', 14), ('Tablet', 5);

INSERT INTO INMATE (Full_Name, Age, Date_of_Birth, Admission_Date, Status, Security_Level, Cell_ID) VALUES 
('Mauro Icardi', 31, '1993-02-19', '2023-01-15', 'Hükümlü', 'Düşük', 1),
('Fatih Terim', 70, '1953-09-04', '2022-05-20', 'Hükümlü', 'Yüksek', 11),
('Fernando Muslera', 37, '1986-06-16', '2023-08-10', 'Tutuklu', 'Düşük', 1),
('Dursun Özbek', 74, '1949-03-25', '2023-02-28', 'Hükümlü', 'Orta', 6),
('Kerem Aktürkoğlu', 25, '1998-10-21', '2023-11-01', 'Tutuklu', 'Düşük', 2),
('Gheorghe Hagi', 59, '1965-02-05', '2022-09-09', 'Hükümlü', 'Yüksek', 12),
('Felipe Melo', 40, '1983-06-26', '2021-12-12', 'Hükümlü', 'Yüksek', 12),
('Arda Turan', 37, '1987-01-30', '2023-03-30', 'Tutuklu', 'Orta', 6),
('Kıvanç Tatlıtuğ', 40, '1983-10-27', '2023-04-14', 'Hükümlü', 'Düşük', 3),
('Kenan İmirzalıoğlu', 49, '1974-06-18', '2022-06-18', 'Tutuklu', 'Düşük', 3),
('Teoman', 56, '1967-11-20', '2023-07-20', 'Hükümlü', 'Düşük', 4),
('Şahan Gökbakar', 43, '1980-10-22', '2023-01-01', 'Tutuklu', 'Orta', 4),
('Uğurcan Çakır', 28, '1996-04-05', '2023-05-05', 'Tutuklu', 'Orta', 7),
('Abdülkadir Ömür', 24, '1999-06-25', '2023-06-25', 'Tutuklu', 'Düşük', 7),
('Şenol Güneş', 71, '1952-06-01', '2021-03-03', 'Hükümlü', 'Yüksek', 13),
('Hami Mandıralı', 55, '1968-07-20', '2022-07-20', 'Hükümlü', 'Orta', 8),
('Volkan Konak', 57, '1967-02-27', '2023-02-27', 'Hükümlü', 'Düşük', 8),
('Yattara', 43, '1980-06-03', '2023-09-03', 'Tutuklu', 'Düşük', 9),
('Gökdeniz Karadeniz', 44, '1980-01-11', '2022-01-11', 'Hükümlü', 'Orta', 9),
('Burak Yılmaz', 38, '1985-07-15', '2021-08-15', 'Tutuklu', 'Yüksek', 13);

INSERT INTO DAVALAR (Crime_Type, Sentence_Length, Court_Name, Court_Date, Case_Status, Inmate_ID) VALUES 
('Şike ve Teşvik', '10 Yıl', 'TFF Tahkim Kurulu', '2011-07-03', 'Karara Bağlandı', 2),
('Şike ve Teşvik', '5 Yıl', 'İstanbul Ağır Ceza', '2012-05-20', 'Temyizde', 4),
('Hatalı Gol Yeme', '2 Yıl', 'PFDK', '2023-05-10', 'Karara Bağlandı', 3),
('Vergi Usulsüzlüğü', '3 Yıl', 'Maliye Bakanlığı', '2023-01-01', 'Devam Ediyor', 1),
('Hakeme İtiraz', '6 Ay', 'Spor Mahkemesi', '2023-09-15', 'Kapandı', 7),
('Basına Saldırı', '1 Yıl', 'Magazin Mahkemesi', '2020-07-01', 'Karara Bağlandı', 8),
('Kamu Malına Zarar', '1 Yıl', 'Trabzon Asliye', '2024-01-10', 'Devam Ediyor', 13),
('Hamsi Kaçakçılığı', '4 Yıl', 'Sürmene Adliyesi', '2023-08-05', 'Karara Bağlandı', 17),
('Telif Hakkı İhlali', '2 Yıl', 'FSEK Mahkemesi', '2024-03-20', 'Devam Ediyor', 11),
('Dizi Setinde Kavga', '1 Yıl', 'Beyoğlu Adliyesi', '2023-12-12', 'Aktif', 9),
('Şike ve Teşvik', '8 Yıl', 'Etik Kurulu', '2011-08-14', 'Karara Bağlandı', 6),
('Hız Sınırı İhlali', '6 Ay', 'Trafik Mahkemesi', '2023-06-30', 'Devam Ediyor', 5),
('Yasadışı Bahis', '2 Yıl', 'Siber Suçlar', '2024-02-05', 'Aktif', 12),
('Görevi Kötüye Kullanma', '5 Yıl', 'Trabzon Ağır Ceza', '2023-10-10', 'Karara Bağlandı', 15),
('Kasten Yaralama', '3 Yıl', 'Spor Güvenlik K.', '2021-12-25', 'Temyizde', 20),
('Evrakta Sahtecilik', '4 Yıl', 'İstanbul Mali', '2022-08-18', 'Karara Bağlandı', 10),
('Mala Zarar Verme', '1 Yıl', 'Bakırköy Adliyesi', '2023-04-04', 'Devam Ediyor', 16),
('Gürültü Yapma', '3 Ay', 'Kabahatler Kanunu', '2023-01-01', 'Kapandı', 14),
('Tehdit', '1 Yıl', 'Kartal Adliyesi', '2024-01-25', 'Aktif', 18),
('Vergi Kaçırma', '3 Yıl', 'Gelir İdaresi', '2023-07-07', 'Devam Ediyor', 19);

INSERT INTO VISITOR (Full_Name, Status) VALUES 
('Wanda Nara', 'Onaylı'), ('Buse Terim', 'Onaylı'), ('Başak Dizer', 'Onaylı'),
('Sinem Kobal', 'Onaylı'), ('Ali Koç', 'Yasaklı'), ('Ertem Şener', 'Reddedildi'), 
('Sinan Engin', 'Özel İzin'), ('Rasim Ozan', 'Yasaklı'), ('Ahmet Çakar', 'Beklemede'),
('Yılmaz Vural', 'Onaylı');

INSERT INTO VISITS (Visit_Date, Inmate_ID, Visitor_ID) VALUES 
('2024-05-01', 1, 1), ('2024-05-02', 2, 2), ('2024-05-03', 9, 3), 
('2024-05-04', 10, 4), ('2024-05-05', 2, 8);

INSERT INTO DISIPLIN_RECORDS (Violation_Type, Violation_Date, Sanction, Location, Inmate_ID) VALUES 
('6-0 İşareti Yapmak', '2024-04-01', 'Hücre Cezası', 'Avlu', 1),
('Hakeme Gözlük İşareti', '2024-04-02', 'Kınama', 'Koridor', 3),
('İmparator Diye Bağırmak', '2024-04-03', 'Sessizlik Cezası', 'Yemekhane', 2),
('Rakibe Tükürme', '2024-04-04', 'Tecrit', 'Spor Salonu', 7);

INSERT INTO TRANSFER_RECORDS (Transfer_Type, Transfer_Date, Target_Cell_ID, Inmate_ID) VALUES 
('Duruşma İçin Adliyeye', '2024-03-01', 1, 1),
('Hastaneye Sevk', '2024-03-02', 19, 2),
('Güvenlik Gerekçesi', '2024-03-03', 11, 4);

-- Önceki işlemlerden kalanları temizlemek için baştan bir GO koyuyoruz
GO

-- =============================================
-- 1. BEKÇİ: YAŞ KONTROLÜ (18 Yaş Altı Yasak)
-- =============================================
CREATE OR ALTER TRIGGER trg_CheckAge
ON INMATE
AFTER INSERT, UPDATE
AS
BEGIN
    -- Eklenenler arasında yaşı 18'den küçük biri var mı?
    IF EXISTS (SELECT * FROM inserted WHERE Age < 18)
    BEGIN
        RAISERROR ('HATA: Cezaevine 18 yaşından küçük mahkum kabul edilemez!', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO -- <-- Bu GO komutu ilk trigger'ı bitirip diğerine geçmeyi sağlar

-- =============================================
-- 2. BEKÇİ: KAPASİTE KONTROLÜ (Tıklım Tıklım Olmasın)
-- =============================================
CREATE OR ALTER TRIGGER trg_CheckCapacity
ON INMATE
AFTER INSERT, UPDATE
AS
BEGIN
    -- Hücre kapasitesini aşan bir durum oluştu mu?
    IF EXISTS (
        SELECT i.Cell_ID
        FROM INMATE i
        JOIN CELL c ON i.Cell_ID = c.Cell_ID
        GROUP BY i.Cell_ID, c.Capacity
        HAVING COUNT(*) > c.Capacity
    )
    BEGIN
        RAISERROR ('HATA: Seçilen hücrenin kapasitesi dolu! Yeni mahkum eklenemez.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO -- <-- İşlemi bitir