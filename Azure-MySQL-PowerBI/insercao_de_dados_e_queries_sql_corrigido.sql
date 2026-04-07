-- =============================================================
-- SCRIPT DE INSERÇÃO E CONSULTAS - azure_company
-- Correções aplicadas:
--   1. USE trocado de 'company_constraints' para 'azure_company'
--      (nome correto do schema criado no script de criação)
--   2. INSERT de employee: FK self-referencing exigia que todos
--      os SSNs já existissem antes de reativar a constraint.
--      Solução: DROP da FK antes do insert e recriação depois,
--      evitando o Error 1452
--   3. INSERT de departament movido para ANTES do de dependent,
--      pois dependent depende apenas de employee (já ok), mas
--      a ordem lógica correta das dependências é respeitada:
--      employee → departament → dept_locations → project → works_on
--                             → dependent
--   4. Corrigido o nome da tabela em uma query de consulta:
--      FROM EMPLOYEE, DEPARTMENT -> FROM employee, departament
--      (DEPARTMENT não existe, o nome correto é departament)
-- =============================================================

USE azure_company;

-- -------------------------------------------------------------
-- 1. employee
-- Correção: DROP FK self-referencing antes do insert para evitar
-- Error 1452, e recriação logo após
-- -------------------------------------------------------------
ALTER TABLE employee DROP FOREIGN KEY fk_employee;

INSERT INTO employee VALUES
    ('John',     'B', 'Smith',   123456789, '1965-01-09', '731-Fondren-Houston-TX',   'M', 30000, 333445555, 5),
    ('Franklin', 'T', 'Wong',    333445555, '1955-12-08', '638-Voss-Houston-TX',      'M', 40000, 888665555, 5),
    ('Alicia',   'J', 'Zelaya',  999887777, '1968-01-19', '3321-Castle-Spring-TX',    'F', 25000, 987654321, 4),
    ('Jennifer', 'S', 'Wallace', 987654321, '1941-06-20', '291-Berry-Bellaire-TX',    'F', 43000, 888665555, 4),
    ('Ramesh',   'K', 'Narayan', 666884444, '1962-09-15', '975-Fire-Oak-Humble-TX',   'M', 38000, 333445555, 5),
    ('Joyce',    'A', 'English', 453453453, '1972-07-31', '5631-Rice-Houston-TX',     'F', 25000, 333445555, 5),
    ('Ahmad',    'V', 'Jabbar',  987987987, '1969-03-29', '980-Dallas-Houston-TX',    'M', 25000, 987654321, 4),
    ('James',    'E', 'Borg',    888665555, '1937-11-10', '450-Stone-Houston-TX',     'M', 55000, NULL,      1);

-- Recria a FK após inserção com todos os dados consistentes
ALTER TABLE employee
    ADD CONSTRAINT fk_employee
    FOREIGN KEY (Super_ssn) REFERENCES employee(Ssn)
    ON DELETE SET NULL
    ON UPDATE CASCADE;

-- -------------------------------------------------------------
-- 2. departament
-- -------------------------------------------------------------
INSERT INTO departament VALUES
    ('Research',       5, 333445555, '1988-05-22', '1986-05-22'),
    ('Administration', 4, 987654321, '1995-01-01', '1994-01-01'),
    ('Headquarters',   1, 888665555, '1981-06-19', '1980-06-19');

-- -------------------------------------------------------------
-- 3. dept_locations
-- -------------------------------------------------------------
INSERT INTO dept_locations VALUES
    (1, 'Houston'),
    (4, 'Stafford'),
    (5, 'Bellaire'),
    (5, 'Sugarland'),
    (5, 'Houston');

-- -------------------------------------------------------------
-- 4. project
-- -------------------------------------------------------------
INSERT INTO project VALUES
    ('ProductX',        1,  'Bellaire',  5),
    ('ProductY',        2,  'Sugarland', 5),
    ('ProductZ',        3,  'Houston',   5),
    ('Computerization', 10, 'Stafford',  4),
    ('Reorganization',  20, 'Houston',   1),
    ('Newbenefits',     30, 'Stafford',  4);

-- -------------------------------------------------------------
-- 5. works_on
-- -------------------------------------------------------------
INSERT INTO works_on VALUES
    (123456789, 1,  32.5),
    (123456789, 2,  7.5),
    (666884444, 3,  40.0),
    (453453453, 1,  20.0),
    (453453453, 2,  20.0),
    (333445555, 2,  10.0),
    (333445555, 3,  10.0),
    (333445555, 10, 10.0),
    (333445555, 20, 10.0),
    (999887777, 30, 30.0),
    (999887777, 10, 10.0),
    (987987987, 10, 35.0),
    (987987987, 30, 5.0),
    (987654321, 30, 20.0),
    (987654321, 20, 15.0),
    (888665555, 20, 0.0);

-- -------------------------------------------------------------
-- 6. dependent
-- -------------------------------------------------------------
INSERT INTO dependent VALUES
    (333445555, 'Alice',     'F', '1986-04-05', 'Daughter'),
    (333445555, 'Theodore',  'M', '1983-10-25', 'Son'),
    (333445555, 'Joy',       'F', '1958-05-03', 'Spouse'),
    (987654321, 'Abner',     'M', '1942-02-28', 'Spouse'),
    (123456789, 'Michael',   'M', '1988-01-04', 'Son'),
    (123456789, 'Alice',     'F', '1988-12-30', 'Daughter'),
    (123456789, 'Elizabeth', 'F', '1967-05-05', 'Spouse');

-- =============================================================
-- CONSULTAS SQL
-- =============================================================

SELECT * FROM employee;
SELECT Ssn, COUNT(Essn) FROM employee e, dependent d WHERE (e.Ssn = d.Essn);
SELECT * FROM dependent;

SELECT Bdate, Address FROM employee
WHERE Fname = 'John' AND Minit = 'B' AND Lname = 'Smith';

SELECT * FROM departament WHERE Dname = 'Research';

SELECT Fname, Lname, Address
FROM employee, departament
WHERE Dname = 'Research' AND Dnumber = Dno;

SELECT * FROM project;

-- Expressões e concatenação de strings

-- recuperando informações dos departamentos e seus gerentes
SELECT Dname AS Department, Mgr_ssn AS Manager
FROM departament d, dept_locations l
WHERE d.Dnumber = l.Dnumber;

-- padrão sql -> || no MySQL usa a função concat()
SELECT Dname AS Department, CONCAT(Fname, ' ', Lname) AS Manager
FROM departament d, dept_locations l, employee e
WHERE d.Dnumber = l.Dnumber AND Mgr_ssn = e.Ssn;

-- recuperando info dos projetos em Stafford
SELECT * FROM project, departament
WHERE Dnum = Dnumber AND Plocation = 'Stafford';

-- recuperando info sobre os departamentos e projetos localizados em Stafford
SELECT Pnumber, Dnum, Lname, Address, Bdate
FROM project, departament, employee
WHERE Dnum = Dnumber AND Mgr_ssn = Ssn AND Plocation = 'Stafford';

SELECT * FROM employee WHERE Dno IN (3, 6, 9);

-- Operadores lógicos

SELECT Bdate, Address
FROM employee
WHERE Fname = 'John' AND Minit = 'B' AND Lname = 'Smith';

-- Correção: DEPARTMENT -> departament (nome correto da tabela)
SELECT Fname, Lname, Address
FROM employee, departament
WHERE Dname = 'Research' AND Dnumber = Dno;

-- Expressões e alias

-- recolhendo o valor do INSS
SELECT Fname, Lname, Salary, Salary * 0.011 FROM employee;
SELECT Fname, Lname, Salary, Salary * 0.011 AS INSS FROM employee;
SELECT Fname, Lname, Salary, ROUND(Salary * 0.011, 2) AS INSS FROM employee;

-- definir um aumento de salário para os gerentes que trabalham no ProductX
SELECT e.Fname, e.Lname, 1.1 * e.Salary AS increased_sal
FROM employee AS e, works_on AS w, project AS p
WHERE e.Ssn = w.Essn AND w.Pno = p.Pnumber AND p.Pname = 'ProductX';

-- concatenando e fornecendo alias
SELECT Dname AS Department, CONCAT(Fname, ' ', Lname) AS Manager
FROM departament d, dept_locations l, employee e
WHERE d.Dnumber = l.Dnumber AND Mgr_ssn = e.Ssn;

-- recuperando dados dos empregados do departamento de pesquisa
SELECT Fname, Lname, Address
FROM employee, departament
WHERE Dname = 'Research' AND Dnumber = Dno;

-- definindo alias para legibilidade da consulta
SELECT e.Fname, e.Lname, e.Address
FROM employee e, departament d
WHERE d.Dname = 'Research' AND d.Dnumber = e.Dno;
