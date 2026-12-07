USE construction_company;
GO

-- Запрос 1 (аналог примера 1). Полная выборка таблицы и по колонкам
SELECT * FROM object;
SELECT id, name FROM object;

-- Запрос 2 (аналог примера 2). Выборка с русскими псевдонимами колонок
SELECT
    name      AS N'Наименование объекта',
    address   AS N'Адрес',
    status    AS N'Статус'
FROM object;

-- Запрос 3 (аналог примера 3). Добавление констант в результирующую выборку
SELECT name, id, 1, N'справочная строка' FROM object;

-- Запрос 4 (аналог примера 4). Условие по значению (сравнение «больше»)
SELECT * FROM contract
WHERE amount > 2000000;

-- Запрос 5 (аналог примера 5). Составное условие и диапазоны:
--   a) два условия через AND   b) BETWEEN   c) NOT BETWEEN
SELECT * FROM contract
WHERE contract_date >= '2026-02-01' AND contract_date <= '2026-03-01';

SELECT * FROM contract
WHERE contract_date BETWEEN '2026-02-01' AND '2026-03-01';

SELECT * FROM contract
WHERE contract_date NOT BETWEEN '2026-02-01' AND '2026-03-01';

-- Запрос 6 (аналог примера 6). Условие по списку значений (IN)
SELECT * FROM contract
WHERE contract_kind IN (N'master', N'order');

-- Запрос 7 (аналог примера 7). Условие точного совпадения текста
SELECT * FROM object
WHERE name = N'БЦ «Гранит»';

-- Запрос 8 (аналог примера 8). Отрицание текстового условия (NOT =)
SELECT * FROM object
WHERE NOT name = N'БЦ «Гранит»';

-- Запрос 9 (аналог примера 9). Поиск по шаблону (LIKE):
-- сотрудники, чья фамилия начинается с «С» (Сидоров), и все Ивановы
SELECT * FROM person
WHERE surname LIKE N'С%';

SELECT * FROM person
WHERE surname LIKE N'Иванов%';

-- Запрос 10 (аналог примера 10). Работа с датой:
-- акты, подписанные в марте 2026 г. (аналог «сделки за февраль 2005»)
SELECT * FROM work_act
WHERE period_from >= '2026-03-01' AND period_from < '2026-04-01';

-- Запрос 11 (аналог примера 11). Сортировка по одному столбцу
SELECT * FROM contract ORDER BY contract_date;
SELECT * FROM object    ORDER BY name;

-- Запрос 12 (аналог примера 12). Диапазон по числу + много ключей сортировки
SELECT contract_no, amount
FROM contract
WHERE amount BETWEEN 1000000 AND 5000000
ORDER BY amount, contract_no;

-- Запрос 13 (аналог примера 13). Обратный порядок сортировки (DESC)
SELECT signed_at FROM work_act
ORDER BY signed_at DESC;

-- Запрос 14 (аналог примера 14). Первые N записей с обратной сортировкой
SELECT TOP 5 contract_no, amount
FROM contract
ORDER BY amount DESC;

-- Запрос 15 (аналог примера 15). Агрегатная сумма: всего подписано актами
SELECT SUM(act_amount) AS N'Всего подписано актами'
FROM work_act;

-- Запрос 16 (аналог примера 16). Агрегатное среднее
SELECT AVG(amount) AS N'Средний договор'
FROM contract;

-- Запрос 17 (аналог примера 17). Число строк, где колонка NOT NULL
SELECT COUNT(contract_no) FROM contract;

-- Запрос 18 (аналог примера 18). То же с псевдонимом
SELECT COUNT(contract_no) AS TOTAL FROM contract;

-- Запрос 19 (аналог примера 19). Максимум значения: MAX и TOP 1 с сортировкой
SELECT MAX(amount) FROM contract;
SELECT TOP 1 contract_no, amount FROM contract ORDER BY amount DESC;

-- Запрос 20 (аналог примера 20). Минимум значения: MIN и TOP 1 с сортировкой.
-- (В методичке вариант «TOP 1 ... ORDER BY ... DESC» для MIN — опечатка:
--  DESC даёт максимум; корректно — ASC.)
SELECT MIN(amount) FROM contract;
SELECT TOP 1 contract_no, amount FROM contract ORDER BY amount ASC;

-- Запрос 21 (аналог примера 21). Число уникальных значений (сравнить
-- с COUNT(contract_no): уникальных видов договоров меньше, чем строк)
SELECT COUNT(DISTINCT contract_kind) FROM contract;

-- Запрос 22 (аналог примера 22). Число записей на каждое уникальное значение
SELECT contract_kind, COUNT(contract_no)
FROM contract
GROUP BY contract_kind
ORDER BY contract_kind;

-- Запрос 23 (аналог примера 23). То же с отсечкой строк до группировки
SELECT contract_kind, COUNT(contract_no)
FROM contract
WHERE contract_kind <> N'master'
GROUP BY contract_kind
ORDER BY contract_kind;

-- Запрос 24 (аналог примера 24). Группировка с ограничением по агрегату
-- (HAVING): объекты, по которым заключено более двух договоров
SELECT o.name, COUNT(c.id) AS TOTAL
FROM object o
JOIN contract c ON c.object_id = o.id
GROUP BY o.name
HAVING COUNT(c.id) > 2
ORDER BY o.name;

-- Запрос 25 (дополнительный, для требуемых 25-ти). Соединение четырёх
-- таблиц: акт -> договор -> объект и исполнитель; сложность выше всех
-- предыдущих аналогов
SELECT c.contract_no,
       o.name   AS N'Объект',
       cp.name  AS N'Исполнитель',
       a.act_amount
FROM work_act a
JOIN contract     c  ON c.id  = a.contract_id
JOIN object       o  ON o.id  = c.object_id
JOIN counterparty cp ON cp.id = c.executor_party_id
ORDER BY a.act_amount DESC;

-- ============================================================================
-- ЧАСТЬ 2. ДОБАВЛЕНИЕ, ИЗМЕНЕНИЕ, УДАЛЕНИЕ (по заданию лабы)
-- ============================================================================

BEGIN TRAN;

-- Вставка одной строки (аналог теста INSERT_INDICATION)
INSERT INTO person (surname, name, middlename, passport_no, position, hire_date)
VALUES (N'Громова', N'Анна', N'Валерьевна', '4509 888888', N'маляр', '2026-11-01');

-- Многострочная вставка
INSERT INTO counterparty (name, inn, phone)
VALUES (N'ООО «Тест-Снаб»', '7711111111', N'+7 495 000-00-01'),
       (N'ООО «Тест-Монтаж»', '7722222222', N'+7 495 000-00-02');

-- Вставка с DEFAULT: статус объекта подставится сам
INSERT INTO object (name, address)
VALUES (N'ТП «Тестовая»', N'г. Москва, ул. Тестовая, 1');

-- Изменение по ключу
UPDATE person
SET position = N'старший маляр'
WHERE passport_no = '4509 888888';

-- Изменение с вычислением: индексация сумм субподрядов на 5%
UPDATE contract
SET amount = amount * 1.05
WHERE contract_kind = N'subcontract';

-- Удаление по условию (демо-объект без договоров)
DELETE FROM object WHERE name = N'ТП «Тестовая»';

-- Демонстрация ссылочной целостности: удаление контрагента, на которого
-- ссылаются договоры, падает с FK-ошибкой (целостность на уровне СУБД)
DELETE FROM counterparty WHERE inn = N'7703456789';  -- ERROR 547
ROLLBACK TRAN;
GO

-- ============================================================================
-- ЧАСТЬ 3. ТРИГГЕРЫ — аналоги примеров раздела 3.5
-- ============================================================================

-- Журнал изменений для аудита (по образцу примеров 1–3: индикация вставки,
-- изменения, удаления — плюс протоколирование в таблицу-журнал)
IF OBJECT_ID(N'person_log') IS NOT NULL DROP TABLE person_log;
GO
CREATE TABLE person_log (
    log_id     int IDENTITY PRIMARY KEY,
    action     nvarchar(20)  NOT NULL,     -- INSERT / UPDATE / DELETE
    name  nvarchar(200) NOT NULL,
    surname  nvarchar(200) NOT NULL,
    middlename  nvarchar(200) NOT NULL,
    changed_at datetime      NOT NULL DEFAULT CURRENT_TIMESTAMP
);
GO

-- Триггер A (аналог INSERT_INDICATION): индикация добавления сотрудника
CREATE TRIGGER person_insert_indication
ON person
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    PRINT N'Запись добавлена';

    DECLARE @name nvarchar(200);
    DECLARE @surname nvarchar(200);
    DECLARE @middlename nvarchar(200);
    SELECT @name = MIN(name) FROM inserted;
    SELECT @surname = MIN(surname) FROM inserted;
    SELECT @middlename = MIN(middlename) FROM inserted;
    INSERT INTO person_log (action, name, surname, middlename) VALUES (N'INSERT', @name, @surname, @middlename);
END;
GO

-- Триггер B (аналог UPDATE_INDICATION): индикация изменения сотрудника
CREATE TRIGGER person_update_indication
ON person
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    PRINT N'Запись изменена';

    DECLARE @name nvarchar(200);
    DECLARE @surname nvarchar(200);
    DECLARE @middlename nvarchar(200);
    SELECT @name = MIN(name) FROM inserted;
    SELECT @surname = MIN(surname) FROM inserted;
    SELECT @middlename = MIN(middlename) FROM inserted;
    INSERT INTO person_log (action, name, surname, middlename) VALUES (N'INSERT', @name, @surname, @middlename);
END;
GO

-- Триггер C (аналог DELETE_INDICATION): индикация удаления сотрудника
CREATE TRIGGER person_delete_indication
ON person
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    PRINT N'Запись удалена';


    DECLARE @name nvarchar(200);
    DECLARE @surname nvarchar(200);
    DECLARE @middlename nvarchar(200);
    SELECT @name = MIN(name) FROM deleted;
    SELECT @surname = MIN(surname) FROM deleted;
    SELECT @middlename = MIN(middlename) FROM deleted;
    INSERT INTO person_log (action, name, surname, middlename) VALUES (N'DELETE', @name, @surname, @middlename);
END;
GO

-- Триггер D (аналог ROLLBACK_EXAMPLE): запрет подписания акта
-- по расторгнутому договору — демонстрация отката транзакции
CREATE TRIGGER act_no_terminated_contract
ON work_act
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN contract c ON c.id = i.contract_id
        WHERE c.status = N'terminated'
    )
    BEGIN
        DECLARE @no nvarchar(50);
        SELECT @no = MIN(c.contract_no)
        FROM inserted i
        JOIN contract c ON c.id = i.contract_id;

        ROLLBACK TRANSACTION;
        DECLARE @msg nvarchar(300) =
            N'Откат! Нельзя подписывать акт по расторгнутому договору '
            + N'№ ' + @no;
        RAISERROR(@msg, 16, 1);
        RETURN;
    END
END;
GO

-- Триггер E (аналог NUMBER_UPDATE — контроль остатка товара):
-- сумма актов по договору не должна превысить сумму самого договора.
-- Это ровно тот инвариант, который в нашей схеме не выразим декларативно.
CREATE TRIGGER act_sum_within_contract
ON work_act
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM contract c
        WHERE c.id IN (SELECT contract_id FROM inserted)
          AND (SELECT ISNULL(SUM(act_amount), 0) FROM work_act
               WHERE contract_id = c.id)
              > c.amount
    )
    BEGIN
        ROLLBACK TRANSACTION;
        ;THROW 50013, N'Откат! Сумма актов превысила сумму договора', 1;
    END
END;
GO

-- ----------------------------------------------------------------------------
-- Тестирование триггеров (каждый тест — в транзакции с откатом)
-- ----------------------------------------------------------------------------

-- Тест A/B: добавление и изменение сотрудника — в сообщениях «Запись
-- добавлена», «Запись изменена», в журнале — строки INSERT и UPDATE
BEGIN TRAN;
    INSERT INTO person (surname, name, middlename, passport_no, position, hire_date)
    VALUES (N'Громова', N'Анна', N'Валерьевна', '4509 888888', N'маляр', '2026-11-01');

    UPDATE person
    SET position = N'старший маляр'
    WHERE passport_no = '4509 888888';

    SELECT action, surname, name, middlename, changed_at FROM person_log;
ROLLBACK TRAN;
GO

-- Тест C: удаление — «Запись удалена», строка DELETE в журнале
BEGIN TRAN;
    INSERT INTO person (surname, name, middlename, passport_no, position, hire_date)
    VALUES (N'Кременев', N'Артур', N'Олегович', '4509 777777', N'каменщик', '2026-10-01');

    DELETE FROM person WHERE passport_no = '4509 777777';
    SELECT action, surname, name, middlename FROM person_log;
ROLLBACK TRAN;
GO

-- Тест D (негативный): сначала расторгаем субподряд, потом пробуем
-- подписать акт по нему — триггер откатывает транзакцию
BEGIN TRAN;
    UPDATE contract SET status = N'terminated'
    WHERE contract_no = N'СП-2026/04';

    INSERT INTO work_act (contract_id, period_from, period_to,
                          act_amount, signed_at, payment_status)
    SELECT id, '2026-06-01', '2026-06-30', 100000, '2026-07-05', N'unpaid'
    FROM contract WHERE contract_no = N'СП-2026/04';
    -- Ожидание: Msg 50013 «Нельзя подписывать акт по расторгнутому договору»
ROLLBACK TRAN;
GO

-- Тест E (негативный): акт, выводящий сумму актов за пределы договора
-- Д-2026/11 (сумма 18 000 000, акты уже на 11 500 000) — вставим акт на 8 млн
BEGIN TRAN;
    INSERT INTO work_act (contract_id, period_from, period_to,
                          act_amount, signed_at, payment_status)
    SELECT id, '2026-06-01', '2026-06-30', 8000000, '2026-07-05', N'unpaid'
    FROM contract WHERE contract_no = N'Д-2026/11';
    -- Ожидание: Msg 50013 «Сумма актов превысила сумму договора»
ROLLBACK TRAN;
GO
