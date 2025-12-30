USE master;
GO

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

-- 6. Прийоми

CREATE TABLE Appointments (
    appointment_id INT IDENTITY(1,1) PRIMARY KEY,
    patient_id INT NOT NULL,
    dentist_id INT NOT NULL,
    service_id INT NOT NULL,
    cabinet_id INT NOT NULL,
    appointment_date DATE NOT NULL CHECK (appointment_date BETWEEN '2020-01-01' AND '2035-12-31'),
    appointment_time TIME NOT NULL,
    purpose NVARCHAR(100),
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id) ON DELETE CASCADE,
    FOREIGN KEY (dentist_id) REFERENCES Dentists(dentist_id),
    FOREIGN KEY (service_id) REFERENCES Services(service_id),
    FOREIGN KEY (cabinet_id) REFERENCES Cabinets(cabinet_id)
);
GO


-- 7. Медичні картки

CREATE TABLE MedicalRecords (
    record_id INT IDENTITY(1,1) PRIMARY KEY,
    patient_id INT NOT NULL,
    diagnosis NVARCHAR(MAX),
    procedures NVARCHAR(MAX),
    recommendations NVARCHAR(MAX),
    record_date DATE DEFAULT GETDATE(),
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id) ON DELETE CASCADE
);
GO


-- 8. Фінанси

CREATE TABLE Finance (
    finance_id INT IDENTITY(1,1) PRIMARY KEY,
    patient_id INT NOT NULL,
    service_id INT NOT NULL,
    payment_method NVARCHAR(50) CHECK (payment_method IN (N'Готівка', N'Картка', N'Страховка')),
    amount DECIMAL(10,2) CHECK (amount > 0),
    payment_date DATE DEFAULT GETDATE(),
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (service_id) REFERENCES Services(service_id)
);
GO


-- 9. Медичні матеріали

CREATE TABLE Materials (
    material_id INT IDENTITY(1,1) PRIMARY KEY,
    material_name NVARCHAR(100) NOT NULL,
    type NVARCHAR(50),
    quantity INT CHECK (quantity >= 0),
    expiration_date DATE CHECK (expiration_date >= GETDATE())
);
GO
