-- ДЗ4, отчеты по базе film_rental.

-- 1. Сколько выдач оформил каждый сотрудник в ноябре 2026 и на какую сумму?
-- Оставляю только сотрудников с тремя и более выдачами.
-- Границы: 01.11.2026 00:00 включаю, 01.12.2026 00:00 уже нет.
-- Проверка границ: выдача 6 вошла в отчёт, выдача 36 не вошла.

select e.full_name AS employee,
      DATE_TRUNC('month', r.issued_at) AS month,
      COUNT(*) AS cnt,
      SUM(r.total_cost) AS total
FROM rentals r
JOIN employees e ON e.id = r.employee_id
WHERE r.issued_at >= TIMESTAMP '2026-11-01 00:00:00'
  AND r.issued_at <  TIMESTAMP '2026-12-01 00:00:00'
GROUP BY e.full_name, DATE_TRUNC('month', r.issued_at)
HAVING COUNT(*) >= 3
ORDER BY total DESC, employee;

-- Получилось: Игорь Ветров — 12 выдач на 2180.00, Анна Соколова — 9 на 1570.00,
-- Мария Ковалёва — 7 на 1120.00. У Дениса Романова 2 выдачи, его отсекает HAVING.

-- 2. Какие выдачи к концу 7 декабря 2026 года просрочены сильнее среднего?
-- Срок уже прошёл, а возврата нет или он был позже 7 декабря.
-- Средняя просрочка считается подзапросом по этой же выборке.
-- Для страницы в ДЗ 7 я выбрал этот отчёт.

SELECT r.id AS rental_id,
       c.full_name AS client,
       r.due_date,
       DATE '2026-12-07' - r.due_date AS overdue_days,
       r.returned_at
FROM rentals r
JOIN clients c ON c.id = r.client_id
WHERE r.issued_at < TIMESTAMP '2026-12-08 00:00:00'
  AND r.due_date < DATE '2026-12-07'
  AND (r.returned_at IS NULL OR r.returned_at > DATE '2026-12-07')
  AND DATE '2026-12-07' - r.due_date >
      (SELECT AVG(DATE '2026-12-07' - r2.due_date)
       FROM rentals r2
       WHERE r2.issued_at < TIMESTAMP '2026-12-08 00:00:00'
         AND r2.due_date < DATE '2026-12-07'
         AND (r2.returned_at IS NULL OR r2.returned_at > DATE '2026-12-07'))
ORDER BY overdue_days DESC, rental_id;

-- Получилось: выдачи 29, 30 и 31 с просрочкой 10, 9 и 8 дней. Средняя — 7 дней.
-- Вручную проверил 30: срок 28.11, вернули 10.12, на 07.12 просрочка 9 дней.

-- 3. Что происходило с экземплярами? Показываю выдачи и возвраты одной лентой.
-- Обе части UNION ALL по три столбца: время, тип события, номер экземпляра.

select r.issued_at AS event_time,
       'Выдача' AS event_type,
       c.id AS copy_id
FROM rentals r
JOIN rental_items ri ON ri.rental_id = r.id
JOIN copies c ON c.id = ri.copy_id
UNION ALL
SELECT r.returned_at::timestamp AS event_time,
       'Возврат' AS event_type,
       c.id AS copy_id
FROM rentals r
JOIN rental_items ri ON ri.rental_id = r.id
JOIN copies c ON c.id = ri.copy_id
WHERE r.returned_at IS NOT NULL
ORDER BY event_time, event_type, copy_id
LIMIT 30;

-- В первых 30 строках 16 выдач и 14 возвратов, значит оба типа событий видны.
-- Первые пять строк:
-- 2026-10-20 12:00:00, Выдача, 1
-- 2026-10-20 12:00:00, Выдача, 25
-- 2026-10-23 00:00:00, Возврат, 1
-- 2026-10-23 00:00:00, Возврат, 25
-- 2026-10-23 16:30:00, Выдача, 2
