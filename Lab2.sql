USE stomatology_clinic_v3;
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

-- Прийоми
INSERT INTO Appointments (patient_id, dentist_id, service_id, cabinet_id, appointment_date, appointment_time, purpose)
VALUES
(1, 1, 1, 1, '2025-09-25', '10:00:00', N'Планове лікування карієсу'),
(2, 2, 3, 2, '2025-09-26', '11:30:00', N'Профілактична чистка'),
(3, 3, 2, 3, '2025-09-27', '09:00:00', N'Підготовка до імплантації');
GO

-- Медичні картки
INSERT INTO MedicalRecords (patient_id, diagnosis, procedures, recommendations, record_date)
VALUES
(1, N'Карієс 14 зуба', N'Пломбування', N'Регулярна чистка, профілактика кожні 6 місяців', '2025-09-25'),
(2, N'Наліт на емалі', N'Професійна чистка', N'Використовувати пасту з фтором', '2025-09-26'),
(3, N'Відсутність 36 зуба', N'План імплантації', N'Підготовка до операції', '2025-09-27');
GO

-- Фінанси
INSERT INTO Finance (patient_id, service_id, payment_method, amount, payment_date)
VALUES
(1, 1, N'Готівка', 800.00, '2025-09-25'),
(2, 3, N'Картка', 600.00, '2025-09-26'),
(3, 2, N'Картка', 7500.00, '2025-09-27');
GO

-- Медичні матеріали
INSERT INTO Materials (material_name, type, quantity, expiration_date)
VALUES
(N'Анестетик Ультракаїн', N'Рідкий', 100, '2026-05-01'),
(N'Пломбувальний матеріал Filtek', N'Композит', 50, '2026-12-15'),
(N'Імплант Astra Tech', N'Металевий', 10, '2028-01-01');
GO



-- Демонстрація роботи CONSTRAINTS (помилкові вставки)

-- Ім’я з цифрами
INSERT INTO Patients (full_name, birth_date, phone, email, address)
VALUES (N'Петро123', '1999-01-01', N'+380501112233', N'petro@example.com', N'Львів, вул. Лесі Українки, 5');

--  Негативна сума у фінансах
INSERT INTO Finance (patient_id, service_id, payment_method, amount, payment_date)
VALUES (1, 1, N'Готівка', -100.00, '2025-09-25');

--  Недопустиме значення для payment_method
INSERT INTO Finance (patient_id, service_id, payment_method, amount, payment_date)
VALUES (1, 1, N'Крипта', 100.00, '2025-09-25');

--  Прострочений матеріал
INSERT INTO Materials (material_name, type, quantity, expiration_date)
VALUES (N'Паста полірувальна', N'Гель', 20, '2020-01-01');
GO



