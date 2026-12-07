-- 4. Негативные тесты (запускать по одному)
-- 4.1. Договор без родителя - упадет по проверке на тип договора
BEGIN TRANSACTION;
INSERT INTO contract (customer_party_id, executor_party_id, contract_kind,
                      contract_no, contract_date, amount)
VALUES ('00000000-0000-0000-0000-000000000002',
        '00000000-0000-0000-0000-000000000003',
        N'subcontract', N'X-1', '2026-01-01', 1000000);
COMMIT;
-- 4.2. Договор двух чужих фирм — триггер trg_contract_own_side должен откатить
BEGIN TRANSACTION;
INSERT INTO contract (customer_party_id, executor_party_id, contract_kind,
                      contract_no, contract_date, amount)
VALUES ('00000000-0000-0000-0000-000000000002',
        '00000000-0000-0000-0000-000000000003',
        N'order', N'X-1', '2026-01-01', 1000000);
COMMIT;

-- 4.3. Второй прораб с пересечением дат — триггер
     trg_one_foreman_per_object должен откатить
BEGIN TRANSACTION;
INSERT INTO project_assignment (person_id, object_id, date_from, date_to, role)
VALUES ('00000000-0000-0000-0000-000000000007',
        '00000000-0000-0000-0000-000000000008',
        '2026-02-01', NULL, N'foreman');
COMMIT;
GO
