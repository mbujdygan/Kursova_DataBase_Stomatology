
USE master;
GO

-- Перевірка та видалення старої бази даних (для чистого старту)
IF DB_ID('stomatology_clinic_v3') IS NOT NULL
BEGIN
    -- Необхідно вимкнути версіонування перед видаленням таблиць або бази, якщо вона була у версіонуванні
    IF EXISTS (SELECT 1 FROM sys.tables WHERE name = 'Dentists' AND temporal_type = 2)
        ALTER TABLE Dentists SET (SYSTEM_VERSIONING = OFF);
    IF EXISTS (SELECT 1 FROM sys.tables WHERE name = 'Services' AND temporal_type = 2)
        ALTER TABLE Services SET (SYSTEM_VERSIONING = OFF);

    ALTER DATABASE stomatology_clinic_v3 SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE stomatology_clinic_v3;
END
GO

CREATE DATABASE stomatology_clinic_v3;
GO

USE stomatology_clinic_v3;
GO

-- 1. Patients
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

-- 2. Dentists
CREATE TABLE Dentists (
    dentist_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name NVARCHAR(100) NOT NULL,
    specialization NVARCHAR(50) CHECK (specialization IN (N'Ортопед', N'Терапевт', N'Ортодонт', N'Хірург', N'Імплантолог')),
    qualification NVARCHAR(50),
    work_schedule NVARCHAR(100),
    CONSTRAINT check_dentist_name CHECK (full_name NOT LIKE '%[^а-щА-ЩЬьЮюЯяІіЇїЄєҐґA-Za-z ]%')
);
GO

-- 3. Staff
CREATE TABLE Staff (
    staff_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name NVARCHAR(100) NOT NULL,
    position NVARCHAR(50),
    duties NVARCHAR(MAX),
    CONSTRAINT check_staff_name CHECK (full_name NOT LIKE '%[^а-щА-ЩЬьЮюЯяІіЇїЄєҐґA-Za-z ]%')
);
GO

-- 4. Services
CREATE TABLE Services (
    service_id INT IDENTITY(1,1) PRIMARY KEY,
    service_name NVARCHAR(100) NOT NULL,
    description NVARCHAR(MAX),
    cost DECIMAL(10,2) CHECK (cost > 0),
    duration_minutes INT CHECK (duration_minutes BETWEEN 10 AND 300),
    CONSTRAINT check_service_name CHECK (service_name NOT LIKE '%[^а-щА-ЩЬьЮюЯяІіЇїЄєҐґA-Za-z ]%')
);
GO

-- 5. Cabinets
CREATE TABLE Cabinets (
    cabinet_id INT IDENTITY(1,1) PRIMARY KEY,
    room_number NVARCHAR(10) UNIQUE,
    equipment NVARCHAR(MAX),
    condition_status NVARCHAR(50) CHECK (condition_status IN (N'Справне', N'На ремонті', N'Не використовується'))
);
GO

-- 6. Appointments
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

-- 7. MedicalRecords
CREATE TABLE MedicalRecords (
    record_id INT IDENTITY(1,1) PRIMARY KEY,
    patient_id INT NOT NULL FOREIGN KEY REFERENCES Patients(patient_id),
    diagnosis NVARCHAR(255),
    procedures NVARCHAR(MAX),
    recommendations NVARCHAR(MAX),
    record_date DATE NOT NULL
);
GO

-- 8. Finance
CREATE TABLE Finance (
    finance_id INT IDENTITY(1,1) PRIMARY KEY,
    patient_id INT NOT NULL FOREIGN KEY REFERENCES Patients(patient_id),
    service_id INT NOT NULL FOREIGN KEY REFERENCES Services(service_id),
    payment_method NVARCHAR(50) CHECK (payment_method IN (N'Готівка', N'Картка', N'Безготівковий')),
    amount DECIMAL(10,2) CHECK (amount > 0),
    payment_date DATE NOT NULL
);
GO

-- 9. Materials
CREATE TABLE Materials (
    material_id INT IDENTITY(1,1) PRIMARY KEY,
    material_name NVARCHAR(100) NOT NULL,
    type NVARCHAR(50),
    quantity INT CHECK (quantity >= 0),
    expiration_date DATE
);
GO

-- ====================================================================================
-- ЧАСТИНА 2: НАПОВНЕННЯ ДАНИМИ
-- ====================================================================================

INSERT INTO Patients (full_name, birth_date, phone, email, address)
VALUES 
(N'Іван Петренко', '2002-05-12', N'+380991112233', N'ivan.petrenko@gmail.com', N'Івано-Франківськ, вул. Галицька, 10'),
(N'Марія Коваль', '1998-09-25', N'+380972223344', N'maria.koval@gmail.com', N'Івано-Франківськ, вул. Незалежності, 34'),
(N'Олег Довбуш', '1985-03-03', N'+380661234567', N'oleg.dovbush@gmail.com', N'Коломия, вул. Шевченка, 12');
GO

INSERT INTO Dentists (full_name, specialization, qualification, work_schedule)
VALUES
(N'Роман Тичковський', N'Ортопед', N'Вища категорія', N'Пн-Пт 09:00-17:00'),
(N'Ольга Бойко', N'Терапевт', N'Перша категорія', N'Вт-Сб 10:00-18:00'),
(N'Андрій Ковальчук', N'Ортодонт', N'Вища категорія', N'Пн-Пт 08:00-16:00');
GO

INSERT INTO Staff (full_name, position, duties)
VALUES
(N'Наталія Іваненко', N'Адміністратор', N'Запис пацієнтів, консультації, ведення журналів'),
(N'Світлана Бондар', N'Касир', N'Розрахунки з пацієнтами, фінансова звітність');
GO

INSERT INTO Services (service_name, description, cost, duration_minutes)
VALUES
(N'Лікування карієсу', N'Пломбування зуба', 800.00, 60),
(N'Імплантація зуба', N'Встановлення імпланта', 7500.00, 120),
(N'Чистка зубів', N'Професійна гігієна ротової порожнини', 600.00, 45),
(N'Видалення зуба', N'Хірургічне видалення зуба', 1000.00, 40);
GO

INSERT INTO Cabinets (room_number, equipment, condition_status)
VALUES
(N'101', N'Стоматологічне крісло, лампа', N'Справне'),
(N'102', N'Рентген-апарат', N'Справне'),
(N'103', N'Ортодонтичне обладнання', N'Справне');
GO

INSERT INTO Appointments (patient_id, dentist_id, service_id, cabinet_id, appointment_date, appointment_time, purpose)
VALUES
(1, 1, 1, 1, '2026-01-25', '10:00:00', N'Планове лікування карієсу'),
(2, 2, 3, 2, '2026-01-26', '11:30:00', N'Профілактична чистка'),
(3, 3, 2, 3, '2026-01-27', '09:00:00', N'Підготовка до імплантації');
GO

INSERT INTO MedicalRecords (patient_id, diagnosis, procedures, recommendations, record_date)
VALUES
(1, N'Карієс 14 зуба', N'Пломбування', N'Регулярна чистка, профілактика кожні 6 місяців', '2026-01-25');
GO

INSERT INTO Finance (patient_id, service_id, payment_method, amount, payment_date)
VALUES
(1, 1, N'Готівка', 800.00, '2026-01-25');
GO

INSERT INTO Materials (material_name, type, quantity, expiration_date)
VALUES
(N'Анестетик Ультракаїн', N'Рідкий', 100, '2026-05-01');
GO

-- ====================================================================================
-- ЧАСТИНА 3: АКТИВАЦІЯ ІСТОРИЧНИХ ТАБЛИЦЬ (SYSTEM VERSIONED)
-- ====================================================================================

-- 3.1. Dentists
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

-- 3.2. Services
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

-- Створення історичних записів для тестування
UPDATE Dentists
SET work_schedule = N'Пн-Ср 09:00-17:00'
WHERE full_name = N'Роман Тичковський';
GO

UPDATE Services
SET cost = 700.00
WHERE service_name = N'Чистка зубів';
GO

-- ====================================================================================
-- ЧАСТИНА 4: ЗБЕРЕЖУВАНІ ПРОЦЕДУРИ GET (ФІЛЬТРАЦІЯ, СОРТУВАННЯ, ПАГІНАЦІЯ)
-- ====================================================================================

-- 4.1. sp_GetDentists
CREATE OR ALTER PROCEDURE dbo.sp_GetDentists
(
    @DentistId INT = NULL, @FullName NVARCHAR(100) = NULL, @Specialization NVARCHAR(50) = NULL,
    @PageSize INT = 20, @PageNumber INT = 1, @SortColumn NVARCHAR(128) = N'dentist_id', @SortDirection BIT = 0
)
AS
BEGIN
    IF @PageNumber < 1 SET @PageNumber = 1; IF @PageSize < 1 SET @PageSize = 20;

    SELECT dentist_id, full_name, specialization, qualification, work_schedule
    FROM dbo.Dentists
    WHERE 
        (@DentistId IS NULL OR dentist_id = @DentistId)
        AND (@Specialization IS NULL OR specialization = @Specialization)
        AND (@FullName IS NULL OR full_name LIKE N'%' + @FullName + N'%')
    ORDER BY 
        CASE WHEN @SortDirection = 0 AND @SortColumn = 'dentist_id' THEN dentist_id END ASC,
        CASE WHEN @SortDirection = 0 AND @SortColumn = 'full_name' THEN full_name END ASC,
        CASE WHEN @SortDirection = 0 AND @SortColumn = 'specialization' THEN specialization END ASC,
        CASE WHEN @SortDirection = 1 AND @SortColumn = 'dentist_id' THEN dentist_id END DESC,
        CASE WHEN @SortDirection = 1 AND @SortColumn = 'full_name' THEN full_name END DESC,
        CASE WHEN @SortDirection = 1 AND @SortColumn = 'specialization' THEN specialization END DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO

-- 4.2. sp_GetServices
CREATE OR ALTER PROCEDURE dbo.sp_GetServices
(
    @ServiceId INT = NULL, @ServiceName NVARCHAR(100) = NULL, @MinCost DECIMAL(10,2) = NULL,
    @MaxCost DECIMAL(10,2) = NULL, @PageSize INT = 20, @PageNumber INT = 1,
    @SortColumn NVARCHAR(128) = N'service_id', @SortDirection BIT = 0
)
AS
BEGIN
    IF @PageNumber < 1 SET @PageNumber = 1; IF @PageSize < 1 SET @PageSize = 20;

    SELECT service_id, service_name, cost, duration_minutes
    FROM dbo.Services
    WHERE 
        (@ServiceId IS NULL OR service_id = @ServiceId)
        AND (@ServiceName IS NULL OR service_name LIKE N'%' + @ServiceName + N'%')
        AND (@MinCost IS NULL OR cost >= @MinCost)
        AND (@MaxCost IS NULL OR cost <= @MaxCost)
    ORDER BY 
        CASE WHEN @SortDirection = 0 AND @SortColumn = 'service_id' THEN service_id END ASC,
        CASE WHEN @SortDirection = 0 AND @SortColumn = 'service_name' THEN service_name END ASC,
        CASE WHEN @SortDirection = 0 AND @SortColumn = 'cost' THEN cost END ASC,
        CASE WHEN @SortDirection = 1 AND @SortColumn = 'service_id' THEN service_id END DESC,
        CASE WHEN @SortDirection = 1 AND @SortColumn = 'service_name' THEN service_name END DESC,
        CASE WHEN @SortDirection = 1 AND @SortColumn = 'cost' THEN cost END DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO

-- ====================================================================================
-- ЧАСТИНА 5: ЗБЕРЕЖУВАНІ ПРОЦЕДУРИ SET (ДОДАВАННЯ/МОДИФІКАЦІЯ + ОБРОБКА ПОМИЛОК)
-- ====================================================================================

-- 5.1. sp_SetPatient
CREATE OR ALTER PROCEDURE dbo.sp_SetPatient
(
    @PatientId INT = NULL OUTPUT, @FullName NVARCHAR(100), @BirthDate DATE = NULL,
    @Phone NVARCHAR(20) = NULL, @Email NVARCHAR(100) = NULL, @Address NVARCHAR(255) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;
    IF @FullName IS NULL OR LTRIM(RTRIM(@FullName)) = N''
    BEGIN RAISERROR(N'Помилка: ПІБ пацієнта є обов’язковим.', 16, 1); RETURN; END

    BEGIN TRY
        IF @PatientId IS NOT NULL -- UPDATE
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM Patients WHERE patient_id = @PatientId)
            BEGIN RAISERROR(N'Помилка: Пацієнта з таким ID не знайдено.', 16, 1); RETURN; END

            UPDATE dbo.Patients
            SET full_name = ISNULL(@FullName, full_name), birth_date = ISNULL(@BirthDate, birth_date),
                phone = ISNULL(@Phone, phone), email = ISNULL(@Email, email), address = ISNULL(@Address, address)
            WHERE patient_id = @PatientId;
            PRINT N'Запис пацієнта ID = ' + CAST(@PatientId AS NVARCHAR(10)) + N' успішно оновлено.';
        END
        ELSE -- INSERT
        BEGIN
            INSERT INTO dbo.Patients (full_name, birth_date, phone, email, address)
            VALUES (@FullName, @BirthDate, @Phone, @Email, @Address);
            SET @PatientId = SCOPE_IDENTITY();
            PRINT N'Новий пацієнт ID = ' + CAST(@PatientId AS NVARCHAR(10)) + N' успішно доданий.';
        END
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(MAX) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
        SET @PatientId = NULL;
    END CATCH
END
GO

-- 5.2. sp_SetAppointment
CREATE OR ALTER PROCEDURE dbo.sp_SetAppointment
(
    @AppointmentId INT = NULL OUTPUT, @PatientId INT, @DentistId INT, @ServiceId INT, 
    @CabinetId INT, @AppointmentDate DATE, @AppointmentTime TIME, @Purpose NVARCHAR(MAX) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @PatientId IS NULL OR @DentistId IS NULL OR @ServiceId IS NULL OR @CabinetId IS NULL
        OR @AppointmentDate IS NULL OR @AppointmentTime IS NULL
    BEGIN RAISERROR(N'Помилка: Обов’язкові поля повинні бути заповнені.', 16, 1); RETURN; END

    -- Перевірка FKs
    IF NOT EXISTS (SELECT 1 FROM Patients WHERE patient_id = @PatientId)
        OR NOT EXISTS (SELECT 1 FROM Dentists WHERE dentist_id = @DentistId)
        OR NOT EXISTS (SELECT 1 FROM Services WHERE service_id = @ServiceId)
        OR NOT EXISTS (SELECT 1 FROM Cabinets WHERE cabinet_id = @CabinetId)
    BEGIN RAISERROR(N'Помилка: Один або кілька довідникових ID не існують.', 16, 1); RETURN; END
    
    -- Перевірка унікальності (зайнятий кабінет)
    IF EXISTS (
        SELECT 1 FROM Appointments 
        WHERE cabinet_id = @CabinetId AND appointment_date = @AppointmentDate
        AND appointment_time = @AppointmentTime AND (@AppointmentId IS NULL OR appointment_id != @AppointmentId)
    )
    BEGIN RAISERROR(N'Помилка: Кабінет вже зайнятий у цей час.', 16, 1); RETURN; END

    BEGIN TRY
        IF @AppointmentId IS NOT NULL -- UPDATE
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM Appointments WHERE appointment_id = @AppointmentId)
            BEGIN RAISERROR(N'Помилка: Прийому з таким ID не знайдено.', 16, 1); RETURN; END

            UPDATE dbo.Appointments
            SET patient_id = @PatientId, dentist_id = @DentistId, service_id = @ServiceId, 
                cabinet_id = @CabinetId, appointment_date = @AppointmentDate, 
                appointment_time = @AppointmentTime, purpose = ISNULL(@Purpose, purpose)
            WHERE appointment_id = @AppointmentId;
            PRINT N'Запис прийому ID = ' + CAST(@AppointmentId AS NVARCHAR(10)) + N' успішно оновлено.';
        END
        ELSE -- INSERT
        BEGIN
            INSERT INTO dbo.Appointments (patient_id, dentist_id, service_id, cabinet_id, appointment_date, appointment_time, purpose)
            VALUES (@PatientId, @DentistId, @ServiceId, @CabinetId, @AppointmentDate, @AppointmentTime, @Purpose);
            SET @AppointmentId = SCOPE_IDENTITY();
            PRINT N'Новий прийом ID = ' + CAST(@AppointmentId AS NVARCHAR(10)) + N' успішно доданий.';
        END
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(MAX) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
        SET @AppointmentId = NULL;
    END CATCH
END
GO

-- ====================================================================================
-- ЧАСТИНА 6: ПРИКЛАДИ ВИКОРИСТАННЯ (ТЕСТУВАННЯ)
-- ====================================================================================

PRINT N'--- ТЕСТУВАННЯ sp_SetPatient (ДОДАВАННЯ) ---';
DECLARE @NewPatientId INT;
EXEC dbo.sp_SetPatient 
    @PatientId = @NewPatientId OUTPUT, @FullName = N'Максим Франко', @BirthDate = '1995-10-10',
    @Phone = N'+380967778899', @Email = N'maxym.franko@test.com';
SELECT N'ID нового пацієнта:' AS ResultType, @NewPatientId AS NewId;
GO

PRINT N'--- ТЕСТУВАННЯ sp_SetPatient (ОНОВЛЕННЯ) ---';
EXEC dbo.sp_SetPatient @PatientId = 1, @FullName = N'Іван Петренко (оновл.)', @Address = N'Київ, проспект Перемоги, 15';
GO

PRINT N'--- ТЕСТУВАННЯ sp_SetAppointment (ДОДАВАННЯ) ---';
DECLARE @NewAppointmentId INT;
EXEC dbo.sp_SetAppointment 
    @AppointmentId = @NewAppointmentId OUTPUT, @PatientId = 2, @DentistId = 1, @ServiceId = 4, 
    @CabinetId = 3, @AppointmentDate = '2026-02-10', @AppointmentTime = '14:30:00', @Purpose = N'Екстрене видалення';
SELECT N'ID нового прийому:' AS ResultType, @NewAppointmentId AS NewId;
GO

PRINT N'--- ТЕСТУВАННЯ sp_GetDentists (ФІЛЬТРАЦІЯ І СОРТУВАННЯ) ---';
EXEC dbo.sp_GetDentists @Specialization = N'Ортопед', @SortColumn = N'full_name', @SortDirection = 0;
GO

PRINT N'--- ТЕСТУВАННЯ ІСТОРИЧНИХ ДАНИХ ---';
SELECT 
    service_name, cost, ValidFrom, ValidTo
FROM 
    Services
FOR SYSTEM_TIME ALL
WHERE 
    service_name = N'Чистка зубів';
GO