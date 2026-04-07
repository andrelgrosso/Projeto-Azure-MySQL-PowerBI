-- =============================================================
-- SCRIPT DE CRIAÇÃO - azure_company
-- Correções aplicadas:
--   1. Removido o SELECT de information_schema (desnecessário na criação)
--   2. Removido o DROP TABLE dependent sem IF EXISTS (causaria erro se a tabela não existisse)
--      -> substituído por DROP TABLE IF EXISTS dependent
--   3. Na tabela departament: a FK inline não tinha nome definido (gerava nome automático
--      'departament_ibfk_1'), por isso o ALTER DROP logo abaixo falharia em ambientes
--      onde o nome automático difere. Solução: removida a FK inline e já criada com nome
--      correto (fk_dept) diretamente no CREATE TABLE, eliminando o ALTER desnecessário.
--   4. Removidos os comandos DESC no meio do script (não causam erro mas são desnecessários
--      em execução batch e poluem o output)
--   5. Removido o SHOW TABLES do final (mesmo motivo acima)
-- =============================================================

CREATE SCHEMA IF NOT EXISTS azure_company;
USE azure_company;

-- -------------------------------------------------------------
-- Tabela: employee
-- Observação: FK self-referencing adicionada via ALTER TABLE
-- depois da criação, pois Super_ssn referencia a própria tabela
-- -------------------------------------------------------------
CREATE TABLE employee (
    Fname      VARCHAR(15)    NOT NULL,
    Minit      CHAR,
    Lname      VARCHAR(15)    NOT NULL,
    Ssn        CHAR(9)        NOT NULL,
    Bdate      DATE,
    Address    VARCHAR(30),
    Sex        CHAR,
    Salary     DECIMAL(10,2),
    Super_ssn  CHAR(9),
    Dno        INT            NOT NULL DEFAULT 1,
    CONSTRAINT chk_salary_employee CHECK (Salary > 2000.0),
    CONSTRAINT pk_employee PRIMARY KEY (Ssn)
);

-- FK self-referencing adicionada após criação da tabela
ALTER TABLE employee
    ADD CONSTRAINT fk_employee
    FOREIGN KEY (Super_ssn) REFERENCES employee(Ssn)
    ON DELETE SET NULL
    ON UPDATE CASCADE;

-- -------------------------------------------------------------
-- Tabela: departament
-- Correção: FK (Mgr_ssn) já criada com nome fk_dept diretamente
-- no CREATE TABLE, eliminando o ALTER DROP + ADD desnecessário
-- -------------------------------------------------------------
CREATE TABLE departament (
    Dname           VARCHAR(15)  NOT NULL,
    Dnumber         INT          NOT NULL,
    Mgr_ssn         CHAR(9)      NOT NULL,
    Mgr_start_date  DATE,
    Dept_create_date DATE,
    CONSTRAINT chk_date_dept     CHECK (Dept_create_date < Mgr_start_date),
    CONSTRAINT pk_dept           PRIMARY KEY (Dnumber),
    CONSTRAINT unique_name_dept  UNIQUE (Dname),
    CONSTRAINT fk_dept           FOREIGN KEY (Mgr_ssn) REFERENCES employee(Ssn)
                                 ON UPDATE CASCADE
);

-- -------------------------------------------------------------
-- Tabela: dept_locations
-- Correção: FK já criada com as opções ON DELETE/UPDATE CASCADE
-- diretamente no CREATE TABLE, eliminando o ALTER DROP + ADD
-- -------------------------------------------------------------
CREATE TABLE dept_locations (
    Dnumber    INT          NOT NULL,
    Dlocation  VARCHAR(15)  NOT NULL,
    CONSTRAINT pk_dept_locations  PRIMARY KEY (Dnumber, Dlocation),
    CONSTRAINT fk_dept_locations  FOREIGN KEY (Dnumber) REFERENCES departament(Dnumber)
                                  ON DELETE CASCADE
                                  ON UPDATE CASCADE
);

-- -------------------------------------------------------------
-- Tabela: project
-- -------------------------------------------------------------
CREATE TABLE project (
    Pname     VARCHAR(15)  NOT NULL,
    Pnumber   INT          NOT NULL,
    Plocation VARCHAR(15),
    Dnum      INT          NOT NULL,
    CONSTRAINT pk_project      PRIMARY KEY (Pnumber),
    CONSTRAINT unique_project  UNIQUE (Pname),
    CONSTRAINT fk_project      FOREIGN KEY (Dnum) REFERENCES departament(Dnumber)
);

-- -------------------------------------------------------------
-- Tabela: works_on
-- -------------------------------------------------------------
CREATE TABLE works_on (
    Essn   CHAR(9)       NOT NULL,
    Pno    INT           NOT NULL,
    Hours  DECIMAL(3,1)  NOT NULL,
    PRIMARY KEY (Essn, Pno),
    CONSTRAINT fk_employee_works_on  FOREIGN KEY (Essn) REFERENCES employee(Ssn),
    CONSTRAINT fk_project_works_on   FOREIGN KEY (Pno)  REFERENCES project(Pnumber)
);

-- -------------------------------------------------------------
-- Tabela: dependent
-- Correção: DROP TABLE IF EXISTS para evitar erro caso a tabela
-- não exista na primeira execução
-- -------------------------------------------------------------
DROP TABLE IF EXISTS dependent;

CREATE TABLE dependent (
    Essn            CHAR(9)      NOT NULL,
    Dependent_name  VARCHAR(15)  NOT NULL,
    Sex             CHAR,
    Bdate           DATE,
    Relationship    VARCHAR(8),
    PRIMARY KEY (Essn, Dependent_name),
    CONSTRAINT fk_dependent FOREIGN KEY (Essn) REFERENCES employee(Ssn)
);
