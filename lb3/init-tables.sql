SET XACT_ABORT ON;
GO

-- ----------------------------------------------------------------------------
-- 0. Очистка (повторный запуск скрипта)
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS ORDERS;
DROP TABLE IF EXISTS PRODUCTS;
DROP TABLE IF EXISTS USERS;
DROP TABLE IF EXISTS CATALOGS;
GO

-- ----------------------------------------------------------------------------
-- 1. DDL
-- ----------------------------------------------------------------------------

CREATE TABLE CATALOGS (
    ID_CATALOG          BIGINT PRIMARY KEY IDENTITY,
    NAME   nvarchar(200) NOT NULL
);

CREATE TABLE PRODUCTS (
    ID_PRODUCT          BIGINT PRIMARY KEY IDENTITY,
    NAME    nvarchar(200) NOT NULL,
    PRICE   DECIMAL(19,2) NOT NULL CONSTRAINT chk_price CHECK (PRICE >= 0),
    COUNT   INT NOT NULL CONSTRAINT chk_count CHECK (COUNT >= 0),
    MARK    FLOAT NOT NULL DEFAULT 0 CONSTRAINT chk_mark CHECK (MARK >= 0),
    DESCRIPTION NVARCHAR(MAX) NOT NULL,
    ID_CATALOG BIGINT NOT NULL CONSTRAINT fk_catalog REFERENCES CATALOGS(ID_CATALOG)
);
CREATE TABLE USERS (
    ID_USER          BIGINT PRIMARY KEY IDENTITY,
    SURNAME    nvarchar(200) NOT NULL,
    PATRONYMYC    nvarchar(200),
    NAME    nvarchar(200) NOT NULL,
    phone       nvarchar(30),
    email       nvarchar(120),
    URL   nvarchar(MAX),
    USERSTATUS nvarchar(20) CONSTRAINT ck_users__status
            CHECK (USERSTATUS IN ('active', 'passive', 'lock', 'gold'))
);
CREATE TABLE ORDERS (
    ID_ORDER          BIGINT PRIMARY KEY IDENTITY,
    ID_USER BIGINT NOT NULL CONSTRAINT fk_users REFERENCES USERS(ID_USER),
    ORDERTIME DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    NUMBER BIGINT NOT NULL CONSTRAINT chk_number CHECK (NUMBER > 0),
    ID_PRODUCT BIGINT NOT NULL CONSTRAINT fk_products REFERENCES PRODUCTS(ID_PRODUCT)
);
-- Индексы на FK: СУБД их не создаёт автоматически
CREATE INDEX idx_products__id_catalog       ON PRODUCTS (ID_CATALOG);
CREATE INDEX idx_orders__id_user      ON ORDERS (ID_USER);
CREATE INDEX idx_orders__id_product      ON ORDERS (ID_PRODUCT);
GO

-- data load
SET IDENTITY_INSERT CATALOGS ON;
INSERT INTO CATALOGS(ID_CATALOG, NAME) VALUES
(1, N'Процессоры'),
(2, N'Материнские платы'),
(3, N'Видеоадаптеры'),
(4, N'Жесткие диски'),
(5, N'Оперативная память');
SET IDENTITY_INSERT CATALOGS OFF;
-- PRODUCTS - 30 rows from the screenshot.
-- WARNING: DESCRIPTION for ID_PRODUCT 7-17, 22, 23 is truncated ("...")
-- in the screenshot; only the visible part is inserted.

-- Needed only if ID_PRODUCT is an IDENTITY column and IDs must be preserved.
SET IDENTITY_INSERT PRODUCTS ON;

INSERT INTO PRODUCTS (ID_PRODUCT, NAME, PRICE, [COUNT], MARK, DESCRIPTION, ID_CATALOG) VALUES
(1,  N'Celeron 1.8',                   1595.00, 10, 3.6, N'Процессор Celeron® 1.8GHz, 128kb, 478-PGA, 400MHz, OEM 0.18', 1),
(2,  N'Celeron 2.0GHz',                1969.00,  2, 3.7, N'Процессор Celeron® 2.0GHz, 128KB, 478-PGA, 400MHz, OEM', 1),
(3,  N'Celeron 2.4GHz',                2109.00,  4, 3.9, N'Процессор Celeron® 2.4GHz, 128kb, 478-PGA, 400MHz, OEM', 1),
(4,  N'Celeron D 320 2.4GHz',          1962.00,  1, 4.1, N'Процессор Celeron® D 320 2.4GHz, 256kb, 478-PGA, 533MHz, OEM', 1),
(5,  N'Celeron D 325 2.53GHz',         2747.00,  6, 4.1, N'Процессор Celeron® D 325 2.53GHz, 256kb, 478-PGA, 533MHz, OEM', 1),
(6,  N'Celeron D 315 2.26GHz',         1880.00,  6, 4.1, N'Процессор Celeron® D 315 2.26GHz, 256kb, 478-PGA, 533MHz, OEM', 1),
(7,  N'Intel Pentium 4 3.2GHz',        7255.00,  5, 4.5, N'Процессор Intel® Pentium®4 3.2GHz, 1Mb, 478-PGA, 800MHz, Hyper-Thre', 1),
(8,  N'Intel Pentium 4 3.0GHz',        6147.00,  1, 4.6, N'Процессор Intel® Pentium®4 3.0GHz, 512kb, 478-PGA, 800MHz, Hyper-Thre', 1),
(9,  N'Intel Pentium 4 3.0GHz',        5673.00, 12, 4.5, N'Процессор Intel® Pentium®4 3.0GHz, 1Mb, 478-PGA, 800MHz, Hyper-Trea', 1),
(10, N'Gigabyte GA-8I848P-RS',         1896.00,  4, 3.9, N'Материнская плата SOCKET-478 Gigabyte GA-8I848P-RS (848P, 800MHz),', 2),
(11, N'Gigabyte GA-8IG1000',           2420.00,  2, 3.8, N'Материнская плата SOCKET-478 Gigabyte GA-8IG1000 (i865G, FSB800,53', 2),
(12, N'Gigabyte GA-8IPE1000G',         2289.00,  6, 3.7, N'Материнская плата SOCKET-478 Gigabyte GA-8IPE1000G (i865PE/800,533', 2),
(13, N'Asustek P4C800-E Delux',        5396.00,  4, 4.1, N'Материнская плата Socket 478 Asustek P4C800-E Delux (875P, FSB800/5', 2),
(14, N'Asustek P4P800-VM\L\865G',      2518.00,  6, 4.4, N'Материнская плата Socket 478 Asustek P4P800-VM\L\865G FSB800/533,', 2),
(15, N'Epox EP-4PDA3I',                2289.00,  5, 4.4, N'Материнская плата Socket 478 Epox EP-4PDA3I (865PE/800MHz), 2ChD', 2),
(16, N'ASUSTEK A9600XT/TD',            5156.00,  2, 4.7, N'Видеоадаптер ASUSTEK A9600XT/TD 128Mb DDR SDRAM, 2x400MHz', 3),
(17, N'ASUSTeK V9520X',                1602.00,  6, 4.0, N'Видеоадаптер ASUSTeK V9520X 128Mb DDR SDRAM, 400MHz DAG, AG', 3),
(18, N'SAPPHIRE 256MB RADEON 9550',    2730.00,  3, 3.6, N'ВИДЕОАДАПТЕР SAPPHIRE 256MB RADEON 9550, TV-Out, DVI, OEM', 3),
(19, N'GIGABYTE AGP GV-N59X128D',      5896.00,  6, 3.6, N'ВИДЕОАДАПТЕРА GIGABYTE AGP GV-N59X128D FX5900XT OEM', 3),
(20, N'Maxtor 6Y120P0',                2456.00,  6, 4.5, N'Винчестер 120 GB Maxtor 6Y120P0, UDMA-133, 7200rpm, 8MB', 4),
(21, N'Maxtor 6B200P0',                3589.00,  4, 4.0, N'Винчестер 200 GB Maxtor 6B200P0, UDMA-133, 7200rpm, 8MB', 4),
(22, N'Samsung SP0812C',               2093.00,  5, 4.0, N'Винчестер 80 GB Samsung SP0812C, SATA, 7200rpm, SpinPoint P80 Seria', 4),
(23, N'Seagate Barracuda ST3160023A',  3139.00,  3, 4.1, N'Винчестер 160 GB Seagate Barracuda ST3160023A, UDMA-100, 7200rpm,', 4),
(24, N'Seagate ST3120026A',            2468.00,  8, 4.2, N'Винчестер 120 GB Seagate ST3120026A, UDMA-100, 7200rpm, 8MB', 4),
(25, N'DDR-400 256MB Kingston',        1085.00, 20, 4.8, N'Оперативная память DDR-400 256MB Kingston', 5),
(26, N'DDR-400 256MB Hynix Original',  1175.00, 15, 4.6, N'Оперативная память DDR-400 256MB Hynix Original', 5),
(27, N'DDR-400 256MB PQI',              899.00, 10, 4.2, N'Оперативная память DDR-400 256MB PQI', 5),
(28, N'DDR-400 512MB Kingston',        1932.00, 20, 4.8, N'Оперативная память DDR-400 512MB Kingston', 5),
(29, N'DDR-400 512MB PQI',             1690.00, 12, 4.2, N'Оперативная память DDR-400 512MB PQI', 5),
(30, N'DDR-400 512MB Hynix',           1717.00,  8, 4.5, N'Оперативная память DDR-400 512MB Hynix', 5);

SET IDENTITY_INSERT PRODUCTS OFF;

SET IDENTITY_INSERT USERS ON;

INSERT INTO USERS (ID_USER, SURNAME, PATRONYMYC, NAME, PHONE, EMAIL, URL, USERSTATUS) VALUES
(1, N'Иванов',    N'Валерьевич',      N'Александр', N'58-98-78',   N'ivanov@email.ru',      NULL,                     N'active'),
(2, N'Прокопчук', N'Иванович',       N'Сергей',    N'9057777777', N'pro@email.ru',         NULL,                     N'passive'),
(3, N'Семенов',   N'Вячеславович',   N'Игорь',     N'9056666100', N'simdyanov@softime.ru', N'http://www.softime.ru', N'active'),
(4, N'Петров',    N'Валеревич',      N'Максим',    NULL,          N'kuznetsov@softime.ru', N'http://www.softime.ru', N'active'),
(5, N'Лосев',     N'Юрьевич',        N'Анатолий',  NULL,          N'losev@email.ru',       NULL,                     N'lock'),
(6, N'Корнеев',   N'Александрович',  N'Александр', N'89-78-36',   N'korneev@domen.ru',     NULL,                     N'gold');

SET IDENTITY_INSERT USERS OFF;

SET IDENTITY_INSERT ORDERS ON;

INSERT INTO ORDERS (ID_ORDER, ID_USER, ORDERTIME, [NUMBER], ID_PRODUCT) VALUES
(4, 3, '2005-04-01 10:39:38.000', 1,  8),
(5, 6, '2005-10-02 09:40:29.000', 2, 10),
(6, 1, '2005-02-18 13:41:05.000', 4, 20),
(7, 3, '2005-10-03 18:20:00.000', 1, 20),
(8, 3, '2005-03-17 19:15:36.000', 1, 20);

SET IDENTITY_INSERT ORDERS OFF;