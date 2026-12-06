-- Инвариант «хотя бы одна сторона договора — наша организация».
-- Условие межтабличное (ссылается на counterparty), CHECK не выразим —
-- поэтому триггер. Он же легализует договоры между двумя нашими юрлицами:
-- обе стороны is_own, условие «хотя бы одна» выполнено.
-- Триггер AFTER пооператорный: строки проверяются через inserted;
-- ROLLBACK откатывает всю транзакцию вставки.
CREATE TRIGGER trg_contract_own_side
ON contract
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN counterparty c1 ON c1.id = i.customer_party_id
        JOIN counterparty c2 ON c2.id = i.executor_party_id
        WHERE c1.is_own = 0 AND c2.is_own = 0
    )
    BEGIN
        ROLLBACK TRANSACTION;
        ;THROW 50001, N'договор должен содержать хотя бы одну нашу сторону', 1;
    END
END;
GO

-- Не более одного действующего прораба на объект в единицу времени.
-- В PostgreSQL это декларативный EXCLUDE USING gist; в SQL Server
-- exclusion-ограничений и диапазонных индексов нет — проверка триггером:
-- пересечения inserted x таблица и inserted x inserted (пооператорный триггер
-- обязан ловить конфликты внутри самого пакета вставки).
CREATE TRIGGER trg_one_foreman_per_object
ON project_assignment
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        -- конфликт с уже существующими строками
        SELECT 1
        FROM inserted i
        WHERE i.role = N'foreman'
          AND EXISTS (
              SELECT 1
              FROM project_assignment p
              WHERE p.id <> i.id
                AND p.object_id = i.object_id
                AND p.role = N'foreman'
                AND p.date_from <= ISNULL(i.date_to, '99991231')
                AND i.date_from <= ISNULL(p.date_to, '99991231')
          )
    )
    OR EXISTS (
        -- конфликт внутри самой вставки (два прораба одним INSERT'ом)
        SELECT 1
        FROM inserted a
        JOIN inserted b ON a.id < b.id
                       AND a.object_id = b.object_id
                       AND a.role = N'foreman' AND b.role = N'foreman'
         AND a.date_from <= ISNULL(b.date_to, '99991231')
         AND b.date_from <= ISNULL(a.date_to, '99991231')
    )
    BEGIN
        ROLLBACK TRANSACTION;
        ;THROW 50002, N'на объекте не может быть двух пересекающихся по времени прорабов', 1;
    END
END;
GO
