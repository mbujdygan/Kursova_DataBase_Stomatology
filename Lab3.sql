USE stomatology_clinic_v3;
GO


-- 1.1. Вибрати всіх ортопедів та їхній розклад
SELECT 
    dentist_id, 
    full_name, 
    work_schedule
FROM 
    Dentists
WHERE 
    specialization = N'Ортопед';
GO

-- 1.2. Вибрати всі послуги, дорожчі за 1000 грн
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

-- 1.3. Вибрати весь адміністративний персонал та їхні обов'язки
SELECT 
    full_name, 
    position, 
    duties
FROM 
    Staff
WHERE 
    position = N'Адміністратор';
GO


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

-- ЗАПИТ 3. Медична історія (Діагноз/Процедури) для конкретного пацієнта (1 JOIN)
SELECT
    P.full_name AS 'Пацієнт',
    MR.record_date AS 'Дата запису',
    MR.diagnosis AS 'Діагноз',
    MR.procedures AS 'Процедури',
    MR.recommendations AS 'Рекомендації'
FROM 
    MedicalRecords MR
INNER JOIN 
    Patients P ON MR.patient_id = P.patient_id
WHERE 
    P.full_name = N'Марія Коваль'
ORDER BY 
    MR.record_date DESC;
GO

-- ЗАПИТ 4. Лікарі, які не мають запланованих прийомів (LEFT JOIN)
-- Використовує LEFT JOIN для пошуку відсутніх зв'язків.
SELECT
    D.full_name AS 'Лікар',
    D.specialization AS 'Спеціалізація'
FROM 
    Dentists D
LEFT JOIN 
    Appointments A ON D.dentist_id = A.dentist_id
WHERE 
    A.dentist_id IS NULL;
GO

-- ЗАПИТ 5. Знайти пацієнтів, які записувалися на прийом, але не на послугу "Імплантація зуба" (2 JOIN)
SELECT DISTINCT
    P.full_name AS 'Пацієнт',
    P.phone AS 'Телефон',
    S.service_name AS 'Замовлена послуга'
FROM 
    Patients P
INNER JOIN 
    Appointments A ON P.patient_id = A.patient_id
INNER JOIN 
    Services S ON A.service_id = S.service_id
WHERE 
    S.service_name != N'Імплантація зуба'
ORDER BY 
    P.full_name;
GO

-- ЗАПИТ 6. Список лікарів, які працювали у кабінеті з Рентген-апаратом (2 JOIN)
SELECT DISTINCT
    D.full_name AS 'Лікар',
    D.specialization AS 'Спеціалізація'
FROM 
    Dentists D
INNER JOIN 
    Appointments A ON D.dentist_id = A.dentist_id
INNER JOIN 
    Cabinets C ON A.cabinet_id = C.cabinet_id
WHERE 
    C.equipment LIKE N'%Рентген-апарат%';
GO