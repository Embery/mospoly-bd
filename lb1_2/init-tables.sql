SET XACT_ABORT ON;
GO

-- ----------------------------------------------------------------------------
-- 0. Очистка (повторный запуск скрипта)
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS project_assignment;
DROP TABLE IF EXISTS work_act;
DROP TABLE IF EXISTS estimate;
DROP TABLE IF EXISTS contract;
DROP TABLE IF EXISTS counterparty;
DROP TABLE IF EXISTS object;
DROP TABLE IF EXISTS person;
DROP TRIGGER  IF EXISTS trg_contract_own_side;
DROP TRIGGER  IF EXISTS trg_one_foreman_per_object;
GO

-- ----------------------------------------------------------------------------
-- 1. DDL
-- ----------------------------------------------------------------------------

CREATE TABLE person (
    id          uniqueidentifier NOT NULL
                CONSTRAINT pk_person PRIMARY KEY DEFAULT NEWSEQUENTIALID(),
    name        nvarchar(200) NOT NULL,
    surname        nvarchar(200) NOT NULL,
    middlename        nvarchar(200) NOT NULL,
    passport_no nvarchar(20)  NOT NULL CONSTRAINT uq_person_passport UNIQUE,
    phone       nvarchar(30),
    email       nvarchar(120),
    position    nvarchar(100),           -- «каменщик», «прораб», «инженер ПТО»
    hire_date   date NOT NULL,
    fire_date   date
);

CREATE TABLE object (
    id      uniqueidentifier NOT NULL
            CONSTRAINT pk_object PRIMARY KEY DEFAULT NEWSEQUENTIALID(),
    name    nvarchar(200) NOT NULL,
    address nvarchar(200) NOT NULL,
    status  nvarchar(20)  NOT NULL CONSTRAINT df_object_status DEFAULT 'construction'
            CONSTRAINT ck_object_status
            CHECK (status IN ('construction', 'delivered', 'closed'))
    -- актуальный прораб не хранится: выводится из project_assignment
    -- (историзируемый факт не помещается в справочник-снимок)
);

CREATE TABLE counterparty (
    id     uniqueidentifier NOT NULL
           CONSTRAINT pk_counterparty PRIMARY KEY DEFAULT NEWSEQUENTIALID(),
    name   nvarchar(200) NOT NULL,
    inn    nvarchar(12)  NOT NULL CONSTRAINT uq_counterparty_inn UNIQUE,
    phone  nvarchar(30),
    email  nvarchar(120),
    is_own bit NOT NULL CONSTRAINT df_counterparty_is_own DEFAULT 0
           -- признак «наша контора»
);

CREATE TABLE contract (
    id                 uniqueidentifier NOT NULL
                       CONSTRAINT pk_contract PRIMARY KEY DEFAULT NEWSEQUENTIALID(),
    object_id          uniqueidentifier NULL CONSTRAINT fk_contract_object REFERENCES object(id),
                       -- NULL только для master
    customer_party_id  uniqueidentifier NOT NULL CONSTRAINT fk_contract_customer REFERENCES counterparty(id),
    executor_party_id  uniqueidentifier NOT NULL CONSTRAINT fk_contract_executor REFERENCES counterparty(id),
    contract_kind      nvarchar(20) NOT NULL
                       CONSTRAINT ck_contract_kind
                       CHECK (contract_kind IN (N'master', N'order', N'subcontract')),
    contract_no        nvarchar(50) NOT NULL CONSTRAINT uq_contract_no UNIQUE,
    contract_date      date NOT NULL,
    amount             numeric(15,2) NOT NULL CONSTRAINT ck_contract_amount CHECK (amount > 0),
    deadline           date,
    status             nvarchar(20) NOT NULL CONSTRAINT df_contract_status DEFAULT 'active'
                       CONSTRAINT ck_contract_status
                       CHECK (status IN ('active', 'done', 'terminated')),
    parent_contract_id uniqueidentifier NULL CONSTRAINT fk_contract_parent REFERENCES contract(id),
    CONSTRAINT ck_contract_selfparent CHECK (id <> parent_contract_id),
    CONSTRAINT ck_contract_master_no_object     CHECK (contract_kind <> N'master' OR object_id          IS NULL),
    CONSTRAINT ck_contract_master_no_parent     CHECK (contract_kind <> N'master' OR parent_contract_id IS NULL),
    CONSTRAINT ck_contract_child_has_parent     CHECK (contract_kind <> N'subcontract' OR parent_contract_id IS NOT NULL)
);

CREATE TABLE estimate (
    id           uniqueidentifier NOT NULL
                 CONSTRAINT pk_estimate PRIMARY KEY DEFAULT NEWSEQUENTIALID(),
    contract_id  uniqueidentifier NOT NULL CONSTRAINT fk_estimate_contract REFERENCES contract(id),
    version      int NOT NULL CONSTRAINT ck_estimate_version CHECK (version > 0),
    content      nvarchar(max),       -- текст сметы: атомарный атрибут документа
    total_amount numeric(15,2) NOT NULL CONSTRAINT ck_estimate_total CHECK (total_amount > 0),
    status       nvarchar(20) NOT NULL CONSTRAINT df_estimate_status DEFAULT 'draft'
                 CONSTRAINT ck_estimate_status CHECK (status IN (N'draft', N'approved')),
    approved_at  date,
    CONSTRAINT uq_estimate_contract_version UNIQUE (contract_id, version)
);

CREATE TABLE work_act (
    id             uniqueidentifier NOT NULL
                   CONSTRAINT pk_work_act PRIMARY KEY DEFAULT NEWSEQUENTIALID(),
    contract_id    uniqueidentifier NOT NULL CONSTRAINT fk_act_contract REFERENCES contract(id),
    period_from    date NOT NULL,
    period_to      date NOT NULL,
    act_amount     numeric(15,2) NOT NULL CONSTRAINT ck_act_amount CHECK (act_amount > 0),
    signed_at      date NOT NULL,
    payment_status nvarchar(20) NOT NULL CONSTRAINT df_act_payment DEFAULT 'unpaid'
                   CONSTRAINT ck_act_payment CHECK (payment_status IN (N'unpaid', N'paid')),
    -- сумма актов <= суммы договора: агрегат по строкам декларативно
    -- не проверяется, контроль — приложением/триггером при подписании
    CONSTRAINT ck_act_period CHECK (period_to >= period_from)
);

CREATE TABLE project_assignment (
    id        uniqueidentifier NOT NULL
              CONSTRAINT pk_assignment PRIMARY KEY DEFAULT NEWSEQUENTIALID(),
    person_id uniqueidentifier NOT NULL CONSTRAINT fk_assignment_person REFERENCES person(id),
    object_id uniqueidentifier NOT NULL CONSTRAINT fk_assignment_object REFERENCES object(id),
    date_from date NOT NULL,
    date_to   date,               -- NULL = работает до сих пор
    role      nvarchar(20) NOT NULL CONSTRAINT ck_assignment_role
              CHECK (role IN (N'worker', N'foreman'))
);

-- Индексы на FK: СУБД их не создаёт автоматически
CREATE INDEX idx_act_contract       ON work_act (contract_id);
CREATE INDEX idx_estimate_contract  ON estimate (contract_id);
CREATE INDEX idx_contract_parent    ON contract (parent_contract_id);
CREATE INDEX idx_contract_object    ON contract (object_id);
CREATE INDEX idx_assignment_person  ON project_assignment (person_id);
CREATE INDEX idx_assignment_object  ON project_assignment (object_id, date_from);
GO
