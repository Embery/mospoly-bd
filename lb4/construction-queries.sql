--a - INNER JOIN 2 таблиц
select *
from contract c
inner join counterparty executor on c.executor_party_id = executor.id;

select *
from project_assignment pa inner join person p on p.id = pa.person_id;

--b - INNER JOIN 3 таблиц
select contract_no, executor.name as executor_name, customer.name as customer_name
from contract c
inner join counterparty executor on c.executor_party_id = executor.id
inner join counterparty customer on c.customer_party_id = customer.id

select pa.date_from, pa.date_to, pa.role, p.surname, p.name, p.middlename, p.position, o.name, o.address, o.status
from project_assignment pa
inner join person p on p.id = pa.person_id
inner join object o on o.id = pa.object_id;

--c - INNER JOIN 4 таблиц
select pa.date_from, pa.date_to, pa.role, p.surname, p.name, p.middlename, p.position, o.name, o.address, o.status, c.contract_no, c.contract_date, c.amount
from project_assignment pa
inner join person p on p.id = pa.person_id
inner join object o on o.id = pa.object_id
inner join contract c on c.object_id = o.id;
--d - Запросы по категориям
--LEFT OUTER JOIN
SELECT c.contract_no,
       c.contract_kind,
       c.amount,
       COUNT(a.id)                AS acts_cnt,
       ISNULL(SUM(a.act_amount), 0) AS executed
FROM contract c
LEFT JOIN work_act a ON a.contract_id = c.id
GROUP BY c.contract_no, c.contract_kind, c.amount
ORDER BY executed ASC;
--RIGHT OUTER JOIN
SELECT cp.name                        AS counterparty,
       cp.is_own                      AS [наша контора],
       c.contract_no                  AS [договор]
from contract c
RIGHT JOIN counterparty cp ON cp.id = c.executor_party_id
ORDER BY cp.name;
--FULL OUTER JOIN
SELECT o.name    AS N'Объект',
       c.contract_no,
       c.amount
FROM object o
FULL OUTER JOIN contract c ON c.object_id = o.id
ORDER BY c.contract_no;
--CROSS JOIN
SELECT p.surname              AS [фамилия],
        p.name              AS [имя],
        p.middlename              AS [отчество],
       o.name                   AS [объект],
       pa.date_from             AS [работает с],
       CASE WHEN pa.id IS NOT NULL
            THEN N'занят'
            ELSE N'— свободен для назначения' END AS [статус]
FROM person p
CROSS JOIN object o
LEFT JOIN project_assignment pa
       ON pa.person_id = p.id
      AND pa.object_id = o.id
      AND pa.date_to IS NULL
ORDER BY p.surname, p.name, p.middlename, o.name;

