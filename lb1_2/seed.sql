-- ----------------------------------------------------------------------------
-- 2. Тестовые данные
--    id заданы ЯВНО возрастающими UUID (байтовая сортировка uniqueidentifier
--    даёт ожидаемый порядок при ORDER BY id). Последующие вставки без id
--    получают NEWSEQUENTIALID().
-- ----------------------------------------------------------------------------

BEGIN TRANSACTION;

-- наша компания
INSERT INTO counterparty (id, name, inn, is_own) VALUES
  ('00000000-0000-0000-0000-000000000001', N'ООО «СтройАльянс»',        '7701234567', 1);

-- внешние: заказчик, маляры (двух ролей!), поставщик
INSERT INTO counterparty (id, name, inn, is_own) VALUES
  ('00000000-0000-0000-0000-000000000002', N'ООО «Инвест-Девелопмент»', '7702345678', 0),
  ('00000000-0000-0000-0000-000000000003', N'ООО «Маляры и К»',         '7703456789', 0),
  ('00000000-0000-0000-0000-000000000004', N'ООО «БетонТрейд»',        '7704567890', 0);

INSERT INTO person (id, surname, name, middlename, passport_no, position, hire_date) VALUES
  ('00000000-0000-0000-0000-000000000005', N'Сидоров', N'Пётр', N'Иванович', '4509 123456', N'прораб',   '2019-03-01'),
  ('00000000-0000-0000-0000-000000000006', N'Иванов', N'Иван', N'Иванович',  '4509 234567', N'каменщик', '2021-06-15'),
  ('00000000-0000-0000-0000-000000000007', N'Петров', N'Пётр', N'Петрович',  '4509 345678', N'каменщик', '2022-02-01');

INSERT INTO object (id, name, address) VALUES
  ('00000000-0000-0000-0000-000000000008', N'ЖК «Северный», корп. 2', N'г. Москва, ул. Полевая, 3'),
  ('00000000-0000-0000-0000-000000000009', N'БЦ «Гранит»',            N'г. Москва, ул. Заводская, 10');

-- рамочный договор с заказчиком: мы исполнитель, объекта нет
INSERT INTO contract (id, object_id, customer_party_id, executor_party_id,
                      contract_kind, contract_no, contract_date, amount,
                      parent_contract_id)
VALUES ('00000000-0000-0000-0000-000000000010',
        NULL,
        '00000000-0000-0000-0000-000000000002',
        '00000000-0000-0000-0000-000000000001',
        N'master', N'РД-2026/01', '2026-01-15', 50000000, NULL);

-- заказ под рамку на объект 1
INSERT INTO contract (id, object_id, customer_party_id, executor_party_id,
                      contract_kind, contract_no, contract_date, amount,
                      parent_contract_id)
VALUES ('00000000-0000-0000-0000-000000000011',
        '00000000-0000-0000-0000-000000000008',
        '00000000-0000-0000-0000-000000000002',
        '00000000-0000-0000-0000-000000000001',
        N'order', N'Д-2026/11', '2026-02-01', 18000000,
        '00000000-0000-0000-0000-000000000010');

-- субподряд: маляры красят стены, мы платим
INSERT INTO contract (id, object_id, customer_party_id, executor_party_id,
                      contract_kind, contract_no, contract_date, amount,
                      parent_contract_id)
VALUES ('00000000-0000-0000-0000-000000000012',
        '00000000-0000-0000-0000-000000000008',
        '00000000-0000-0000-0000-000000000001',
        '00000000-0000-0000-0000-000000000003',
        N'subcontract', N'СП-2026/04', '2026-02-10', 1200000,
        '00000000-0000-0000-0000-000000000011');

-- обратная услуга: маляры — наш заказчик (плитка в их санузле)
INSERT INTO contract (id, object_id, customer_party_id, executor_party_id,
                      contract_kind, contract_no, contract_date, amount,
                      parent_contract_id)
VALUES ('00000000-0000-0000-0000-000000000013',
        '00000000-0000-0000-0000-000000000009',
        '00000000-0000-0000-0000-000000000003',
        '00000000-0000-0000-0000-000000000001',
        N'order', N'Д-2026/15', '2026-03-01', 85000, NULL);

-- поставка бетона: поставщик — обязанная (исполняющая) сторона
INSERT INTO contract (id, object_id, customer_party_id, executor_party_id,
                      contract_kind, contract_no, contract_date, amount,
                      parent_contract_id)
VALUES ('00000000-0000-0000-0000-000000000014',
        '00000000-0000-0000-0000-000000000008',
        '00000000-0000-0000-0000-000000000001',
        '00000000-0000-0000-0000-000000000004',
        N'subcontract', N'СП-2026/07', '2026-02-20', 2400000,
        '00000000-0000-0000-0000-000000000011');

-- смета: две версии (черновик и утверждённая)
INSERT INTO estimate (id, contract_id, version, content, total_amount, status, approved_at)
VALUES
  ('00000000-0000-0000-0000-000000000020',
   '00000000-0000-0000-0000-000000000011', 1,
   N'Черновик: черновая отделка 3-х этажей, материалы по прайсу поставщика',
   18500000, N'draft', NULL),
  ('00000000-0000-0000-0000-000000000021',
   '00000000-0000-0000-0000-000000000011', 2,
   N'Утверждено: черновая отделка 3-х этажей, окончательные цены',
   18000000, N'approved', '2026-02-05');

-- акты
INSERT INTO work_act (id, contract_id, period_from, period_to,
                      act_amount, signed_at, payment_status)
VALUES
  ('00000000-0000-0000-0000-000000000030',
   '00000000-0000-0000-0000-000000000011', '2026-03-01', '2026-03-31',
   5400000, '2026-04-05', N'paid'),
  ('00000000-0000-0000-0000-000000000031',
   '00000000-0000-0000-0000-000000000011', '2026-04-01', '2026-04-30',
   6100000, '2026-05-06', N'unpaid'),
  ('00000000-0000-0000-0000-000000000032',
   '00000000-0000-0000-0000-000000000012', '2026-03-01', '2026-03-31',
   450000, '2026-04-10', N'paid');

-- персонал на объектах (Сидоров — действующий прораб обоих объектов)
INSERT INTO project_assignment (id, person_id, object_id, date_from, date_to, role)
VALUES
  ('00000000-0000-0000-0000-000000000040',
   '00000000-0000-0000-0000-000000000005',
   '00000000-0000-0000-0000-000000000008', '2026-01-20', NULL, N'foreman'),
  ('00000000-0000-0000-0000-000000000041',
   '00000000-0000-0000-0000-000000000005',
   '00000000-0000-0000-0000-000000000009', '2026-02-15', NULL, N'foreman'),
  ('00000000-0000-0000-0000-000000000042',
   '00000000-0000-0000-0000-000000000006',
   '00000000-0000-0000-0000-000000000008', '2026-02-01', NULL, N'worker'),
  ('00000000-0000-0000-0000-000000000043',
   '00000000-0000-0000-0000-000000000007',
   '00000000-0000-0000-0000-000000000008', '2026-02-01', NULL, N'worker'),
  ('00000000-0000-0000-0000-000000000044',
   '00000000-0000-0000-0000-000000000006',
   '00000000-0000-0000-0000-000000000009', '2026-03-01', '2026-03-15', N'worker');

COMMIT;
GO

-- ----------------------------------------------------------------------------
-- 3. Демонстрационные запросы
-- ----------------------------------------------------------------------------

-- 3.1. Дебиторка: нам должны (наша сторона — исполнитель, акт не оплачен)
SELECT c.contract_no, cp.name AS debtor, SUM(a.act_amount) AS debt
FROM work_act a
JOIN contract c      ON c.id = a.contract_id
JOIN counterparty cp ON cp.id = c.customer_party_id
JOIN counterparty me ON me.id = c.executor_party_id
WHERE a.payment_status = N'unpaid' AND me.is_own = 1
GROUP BY c.contract_no, cp.name;

-- 3.2. Кредиторка: мы должны (зеркальный запрос — та же таблица)
SELECT c.contract_no, cp.name AS creditor, SUM(a.act_amount) AS debt
FROM work_act a
JOIN contract c      ON c.id = a.contract_id
JOIN counterparty cp ON cp.id = c.executor_party_id
JOIN counterparty me ON me.id = c.customer_party_id
WHERE a.payment_status = N'unpaid' AND me.is_own = 1
GROUP BY c.contract_no, cp.name;

-- 3.3. Освоение по договорам
SELECT c.contract_no, c.amount,
       COALESCE(SUM(a.act_amount), 0) AS done,
       CAST(ROUND(COALESCE(SUM(a.act_amount), 0) * 100.0 / c.amount, 1) AS numeric(10,1)) AS pct
FROM contract c
LEFT JOIN work_act a ON a.contract_id = c.id
GROUP BY c.id, c.contract_no, c.amount
ORDER BY c.contract_no;

-- 3.4. Освоение рамочного договора (агрегат по дочерним)
SELECT p.contract_no AS master, SUM(a.act_amount) AS done_under_frame
FROM contract p
LEFT JOIN contract ch ON ch.parent_contract_id = p.id
LEFT JOIN work_act a  ON a.contract_id = ch.id
WHERE p.contract_kind = N'master'
GROUP BY p.contract_no;

-- 3.5. Контрагенты, выступавшие и заказчиком, и исполнителем
SELECT cp.name
FROM contract c1
JOIN counterparty cp ON cp.id = c1.customer_party_id
WHERE cp.is_own = 0
  AND EXISTS (SELECT 1 FROM contract c2
              WHERE c2.executor_party_id = cp.id);

-- 3.6. Состав объекта «ЖК Северный» на дату (включая прораба)
SELECT p.name, p.surname, p.middlename, pa.role
FROM project_assignment pa
JOIN person p ON p.id = pa.person_id
WHERE pa.object_id = '00000000-0000-0000-0000-000000000008'
  AND '2026-03-10' >= pa.date_from
  AND ('2026-03-10' <= pa.date_to OR pa.date_to IS NULL)
ORDER BY pa.role, p.surname, p.name, p.middlename;

-- 3.7. Действующий прораб объекта «ЖК Северный»
SELECT p.surname, p.middlename, pa.role
FROM project_assignment pa
JOIN person p ON p.id = pa.person_id
WHERE pa.object_id = '00000000-0000-0000-0000-000000000008'
  AND pa.role = N'foreman'
  AND pa.date_to IS NULL;

-- 3.8. Демонстрация возрастающих UUID (байтовый порядок uniqueidentifier)
SELECT c.contract_no, c.id
FROM contract c
ORDER BY c.id;
GO
