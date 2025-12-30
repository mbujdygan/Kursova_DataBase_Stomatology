
USE master;
GO

-- Перевірка та видалення старої бази даних (для чистого старту)
IF DB_ID('stomatology_clinic_v3') IS NOT NULL
BEGIN
    ALTER DATABASE stomatology_clinic_v3 SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE stomatology_clinic_v3;
END
GO

CREATE DATABASE stomatology_clinic_v3;
GO

USE stomatology_clinic_v3;
GO


-- 1. Пацієнти
CREATE TABLE Patients (
    patient_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name NVARCHAR(100) NOT NULL,
    birth_date DATE CHECK (birth_date < GETDATE()),
    phone NVARCHAR(20) UNIQUE CHECK (phone LIKE '+%' OR phone LIKE '0%'),
    email NVARCHAR(100) UNIQUE CHECK (email LIKE '%@%.%'),
    address NVARCHAR(255),
    CONSTRAINT check_patient_name CHECK (full_name NOT LIKE '%[^а-щА-ЩЬьЮюЯяІіЇїЄєҐґA-Za-z ]%')
);
GO

-- 2. Лікарі-стоматологи
CREATE TABLE Dentists (
    dentist_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name NVARCHAR(100) NOT NULL,
    specialization NVARCHAR(50) CHECK (specialization IN (N'Ортопед', N'Терапевт', N'Ортодонт', N'Хірург', N'Імплантолог')),
    qualification NVARCHAR(50),
    work_schedule NVARCHAR(100),
    CONSTRAINT check_dentist_name CHECK (full_name NOT LIKE '%[^а-щА-ЩЬьЮюЯяІіЇїЄєҐґA-Za-z ]%')
);
GO

-- 3. Адміністративний персонал
CREATE TABLE Staff (
    staff_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name NVARCHAR(100) NOT NULL,
    position NVARCHAR(50),
    duties NVARCHAR(MAX),
    CONSTRAINT check_staff_name CHECK (full_name NOT LIKE '%[^а-щА-ЩЬьЮюЯяІіЇїЄєҐґA-Za-z ]%')
);
GO


-- 4. Медичні послуги
CREATE TABLE Services (
    service_id INT IDENTITY(1,1) PRIMARY KEY,
    service_name NVARCHAR(100) NOT NULL,
    description NVARCHAR(MAX),
    cost DECIMAL(10,2) CHECK (cost > 0),
    duration_minutes INT CHECK (duration_minutes BETWEEN 10 AND 300),
    CONSTRAINT check_service_name CHECK (service_name NOT LIKE '%[^а-щА-ЩЬьЮюЯяІіЇїЄєҐґA-Za-z ]%')
);
GO

-- 5. Кабінети
CREATE TABLE Cabinets (
    cabinet_id INT IDENTITY(1,1) PRIMARY KEY,
    room_number NVARCHAR(10) UNIQUE,
    equipment NVARCHAR(MAX),
    condition_status NVARCHAR(50) CHECK (condition_status IN (N'Справне', N'На ремонті', N'Не використовується'))
);
GO

-- 6. Прийоми (Зв'язуюча таблиця)
CREATE TABLE Appointments (
    appointment_id INT IDENTITY(1,1) PRIMARY KEY,
    patient_id INT NOT NULL FOREIGN KEY REFERENCES Patients(patient_id),
    dentist_id INT NOT NULL FOREIGN KEY REFERENCES Dentists(dentist_id),
    service_id INT NOT NULL FOREIGN KEY REFERENCES Services(service_id),
    cabinet_id INT NOT NULL FOREIGN KEY REFERENCES Cabinets(cabinet_id),
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    purpose NVARCHAR(MAX),
    CONSTRAINT UQ_Appointment UNIQUE (appointment_date, appointment_time, cabinet_id)
);
GO

-- 7. Медичні картки
CREATE TABLE MedicalRecords (
    record_id INT IDENTITY(1,1) PRIMARY KEY,
    patient_id INT NOT NULL FOREIGN KEY REFERENCES Patients(patient_id),
    diagnosis NVARCHAR(255),
    procedures NVARCHAR(MAX),
    recommendations NVARCHAR(MAX),
    record_date DATE NOT NULL
);
GO

-- 8. Фінанси
CREATE TABLE Finance (
    finance_id INT IDENTITY(1,1) PRIMARY KEY,
    patient_id INT NOT NULL FOREIGN KEY REFERENCES Patients(patient_id),
    service_id INT NOT NULL FOREIGN KEY REFERENCES Services(service_id),
    payment_method NVARCHAR(50) CHECK (payment_method IN (N'Готівка', N'Картка', N'Безготівковий')),
    amount DECIMAL(10,2) CHECK (amount > 0),
    payment_date DATE NOT NULL
);
GO

-- 9. Медичні матеріали
CREATE TABLE Materials (
    material_id INT IDENTITY(1,1) PRIMARY KEY,
    material_name NVARCHAR(100) NOT NULL,
    type NVARCHAR(50),
    quantity INT CHECK (quantity >= 0),
    expiration_date DATE
);
GO


-- Пацієнти
INSERT INTO Patients (full_name, birth_date, phone, email, address)
VALUES 
(N'Іван Петренко', '2002-05-12', N'+380991112233', N'ivan.petrenko@gmail.com', N'Івано-Франківськ, вул. Галицька, 10'),
(N'Марія Коваль', '1998-09-25', N'+380972223344', N'maria.koval@gmail.com', N'Івано-Франківськ, вул. Незалежності, 34'),
(N'Олег Довбуш', '1985-03-03', N'+380661234567', N'oleg.dovbush@gmail.com', N'Коломия, вул. Шевченка, 12');
GO

-- Лікарі
INSERT INTO Dentists (full_name, specialization, qualification, work_schedule)
VALUES
(N'Роман Тичковський', N'Ортопед', N'Вища категорія', N'Пн-Пт 09:00-17:00'),
(N'Ольга Бойко', N'Терапевт', N'Перша категорія', N'Вт-Сб 10:00-18:00'),
(N'Андрій Ковальчук', N'Ортодонт', N'Вища категорія', N'Пн-Пт 08:00-16:00');
GO

-- Адміністративний персонал
INSERT INTO Staff (full_name, position, duties)
VALUES
(N'Наталія Іваненко', N'Адміністратор', N'Запис пацієнтів, консультації, ведення журналів'),
(N'Світлана Бондар', N'Касир', N'Розрахунки з пацієнтами, фінансова звітність');
GO

-- Медичні послуги
INSERT INTO Services (service_name, description, cost, duration_minutes)
VALUES
(N'Лікування карієсу', N'Пломбування зуба', 800.00, 60),
(N'Імплантація зуба', N'Встановлення імпланта', 7500.00, 120),
(N'Чистка зубів', N'Професійна гігієна ротової порожнини', 600.00, 45),
(N'Видалення зуба', N'Хірургічне видалення зуба', 1000.00, 40);
GO

-- Кабінети
INSERT INTO Cabinets (room_number, equipment, condition_status)
VALUES
(N'101', N'Стоматологічне крісло, лампа', N'Справне'),
(N'102', N'Рентген-апарат', N'Справне'),
(N'103', N'Ортодонтичне обладнання', N'Справне');
GO

-- Прийоми (Дата встановлена на майбутнє, щоб уникнути конфліктів з GETDATE() для ValidFrom)
INSERT INTO Appointments (patient_id, dentist_id, service_id, cabinet_id, appointment_date, appointment_time, purpose)
VALUES
(1, 1, 1, 1, '2026-01-25', '10:00:00', N'Планове лікування карієсу'),
(2, 2, 3, 2, '2026-01-26', '11:30:00', N'Профілактична чистка'),
(3, 3, 2, 3, '2026-01-27', '09:00:00', N'Підготовка до імплантації');
GO

-- Медичні картки
INSERT INTO MedicalRecords (patient_id, diagnosis, procedures, recommendations, record_date)
VALUES
(1, N'Карієс 14 зуба', N'Пломбування', N'Регулярна чистка, профілактика кожні 6 місяців', '2026-01-25'),
(2, N'Наліт на емалі', N'Професійна чистка', N'Використовувати пасту з фтором', '2026-01-26'),
(3, N'Відсутність 36 зуба', N'План імплантації', N'Підготовка до операції', '2026-01-27');
GO

-- Фінанси
INSERT INTO Finance (patient_id, service_id, payment_method, amount, payment_date)
VALUES
(1, 1, N'Готівка', 800.00, '2026-01-25'),
(2, 3, N'Картка', 600.00, '2026-01-26'),
(3, 2, N'Картка', 7500.00, '2026-01-27');
GO

-- Медичні матеріали
INSERT INTO Materials (material_name, type, quantity, expiration_date)
VALUES
(N'Анестетик Ультракаїн', N'Рідкий', 100, '2026-05-01'),
(N'Пломбувальний матеріал Filtek', N'Композит', 50, '2026-12-15'),
(N'Імплант Astra Tech', N'Металевий', 10, '2028-01-01');
GO

-- 3.1. Таблиця Dentists
ALTER TABLE Dentists
ADD 
    ValidFrom DATETIME2 GENERATED ALWAYS AS ROW START HIDDEN 
        CONSTRAINT DF_Dentists_ValidFrom DEFAULT SYSUTCDATETIME(),
    ValidTo DATETIME2 GENERATED ALWAYS AS ROW END HIDDEN 
        CONSTRAINT DF_Dentists_ValidTo DEFAULT CONVERT(DATETIME2, '9999-12-31 23:59:59.9999999'),
    PERIOD FOR SYSTEM_TIME (ValidFrom, ValidTo);
GO

ALTER TABLE Dentists
SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE = dbo.Dentists_History));
GO

-- 3.2. Таблиця Services
ALTER TABLE Services
ADD 
    ValidFrom DATETIME2 GENERATED ALWAYS AS ROW START HIDDEN 
        CONSTRAINT DF_Services_ValidFrom DEFAULT SYSUTCDATETIME(),
    ValidTo DATETIME2 GENERATED ALWAYS AS ROW END HIDDEN 
        CONSTRAINT DF_Services_ValidTo DEFAULT CONVERT(DATETIME2, '9999-12-31 23:59:59.9999999'),
    PERIOD FOR SYSTEM_TIME (ValidFrom, ValidTo);
GO

ALTER TABLE Services
SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE = dbo.Services_History));
GO



DECLARE @InitialTime DATETIME2 = SYSUTCDATETIME(); -- Фіксуємо час першого оновлення

-- Зміна 1: Лікар Роман Тичковський змінює розклад
UPDATE Dentists
SET work_schedule = N'Пн-Ср 09:00-17:00'
WHERE full_name = N'Роман Тичковський';
GO

-- Зміна 2: Збільшення вартості "Чистки зубів"
UPDATE Services
SET cost = 700.00
WHERE service_name = N'Чистка зубів';
GO


-- 5.1. ПРОСТІ ЗАПИТИ (Вибірка з окремих таблиць)

-- Вибрати всіх ортопедів та їхній розклад (поточна версія)
SELECT 
    dentist_id, 
    full_name, 
    work_schedule
FROM 
    Dentists
WHERE 
    specialization = N'Ортопед';
GO

-- Вибрати всі послуги, дорожчі за 1000 грн (поточна версія)
SELECT 
    service_name, 
    cost
FROM 
    Services
WHERE 
    cost > 1000.00
ORDER BY 
    cost DESC;
GO


-- 5.2. СКЛАДНІ ЗАПИТИ (Вибірка з об'єднання таблиць)

-- ЗАПИТ 1. Повний список прийомів: Пацієнт, Лікар, Послуга, Кабінет (4 JOIN)
SELECT
    A.appointment_date AS 'Дата',
    A.appointment_time AS 'Час',
    P.full_name AS 'Пацієнт',
    D.full_name AS 'Лікар',
    S.service_name AS 'Послуга',
    C.room_number AS 'Кабінет'
FROM 
    Appointments A
INNER JOIN 
    Patients P ON A.patient_id = P.patient_id
INNER JOIN 
    Dentists D ON A.dentist_id = D.dentist_id
INNER JOIN 
    Services S ON A.service_id = S.service_id
INNER JOIN 
    Cabinets C ON A.cabinet_id = C.cabinet_id
ORDER BY 
    A.appointment_date, A.appointment_time;
GO

-- ЗАПИТ 2. Фінансові операції: Хто, За що заплатив і Скільки (2 JOIN)
SELECT
    F.payment_date AS 'Дата оплати',
    P.full_name AS 'Пацієнт',
    S.service_name AS 'Послуга',
    F.amount AS 'Сума (грн)',
    F.payment_method AS 'Метод оплати'
FROM 
    Finance F
INNER JOIN 
    Patients P ON F.patient_id = P.patient_id
INNER JOIN 
    Services S ON F.service_id = S.service_id
ORDER BY 
    F.payment_date DESC;
GO

-- 5.3. ЗАПИТИ ДО ІСТОРИЧНИХ ТАБЛИЦЬ

-- ЗАПИТ H1. Уся історія змін розкладу лікаря Романа Тичковського (FOR SYSTEM_TIME ALL)
SELECT 
    full_name, 
    work_schedule, 
    ValidFrom, 
    ValidTo
FROM 
    Dentists
FOR SYSTEM_TIME ALL
WHERE 
    full_name = N'Роман Тичковський'
ORDER BY 
    ValidFrom;
GO

-- ЗАПИТ H2. Історична вартість послуги "Чистка зубів" (FOR SYSTEM_TIME ALL)
-- Покаже як початкову вартість (600.00), так і нову (700.00)
SELECT 
    service_name, 
    cost, 
    ValidFrom, 
    ValidTo
FROM 
    Services
FOR SYSTEM_TIME ALL
WHERE 
    service_name = N'Чистка зубів'
ORDER BY 
    ValidFrom;
GO