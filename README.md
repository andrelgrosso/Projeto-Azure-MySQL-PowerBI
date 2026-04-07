# Desafio de Projeto — Integrando MySQL Azure com Power BI
 
> **Bootcamp:** Data Analytics com Power BI — DIO  
> **Dataset:** Sample Company (`azure_company`)  
> **Ferramentas:** MySQL Flexible Server (Azure) · Power BI Desktop · Power Query
 
---
 
## 📋 Descrição
 
Este projeto integra um banco de dados MySQL hospedado no Azure com o Power BI Desktop, realizando a ingestão, verificação e transformação dos dados da empresa fictícia `azure_company`. O banco contém tabelas de colaboradores, departamentos, projetos, localizações e dependentes.
 
---
 
## 🗂️ Estrutura do Banco de Dados
 
| Tabela | Descrição |
|---|---|
| `employee` | Colaboradores, salários e hierarquia |
| `departament` | Departamentos e gerentes |
| `dept_locations` | Localizações por departamento |
| `project` | Projetos da empresa |
| `works_on` | Horas trabalhadas por colaborador/projeto |
| `dependent` | Dependentes dos colaboradores |
 
---
 
## 🔧 Diretrizes para Transformação dos Dados
 
### 2.1 Verificação de cabeçalhos e tipos de dados
 
Após conectar o Power BI ao MySQL no Azure, as tabelas foram inspecionadas no Power Query Editor. Os cabeçalhos estão consistentes com o schema definido no script SQL:
 
- `employee`: Fname, Minit, Lname, Ssn, Bdate, Address, Sex, Salary, Super_ssn, Dno
- `departament`: Dname, Dnumber, Mgr_ssn, Mgr_start_date, Dept_create_date
- `dept_locations`: Dnumber, Dlocation
- `project`: Pname, Pnumber, Plocation, Dnum
- `works_on`: Essn, Pno, Hours
- `dependent`: Essn, Dependent_name, Sex, Bdate, Relationship
 
---
 
### 2.2 Conversão de valores monetários para Double Preciso
 
O campo `Salary` na tabela `employee` é declarado como `DECIMAL(10,2)` no MySQL. No Power Query, o tipo foi ajustado para **Número Decimal Fixo** (equivalente a double preciso) para garantir precisão nos cálculos financeiros e evitar arredondamentos indesejados.
 
---
 
### 2.3 Verificação e tratamento de nulos
 
A coluna `Super_ssn` admite `NULL` conforme a constraint do script SQL (`on delete set null`). Ao verificar os dados:
 
- **James E. Borg** (SSN: 888665555) possui `Super_ssn = NULL` — confirmado como gerente geral (topo da hierarquia), único neste dataset com este campo vazio.
- Todos os demais colaboradores possuem `Super_ssn` preenchido.
- Nulos em `Super_ssn` **não foram removidos**, pois representam informação válida (gerente raiz).
 
> **Como essa conclusão foi obtida:** na inserção SQL, James Borg é o único dos 8 colaboradores com `Super_ssn = NULL`, possui o maior salário (55.000) e está alocado no departamento `Headquarters` — do qual é também o gerente (`Mgr_ssn = 888665555`). Franklin Wong e Jennifer Wallace têm `Super_ssn = 888665555`, confirmando que reportam a ele.
 
---
 
### 2.4 Employees com nulos em Super_ssn — verificação de gerentes
 
Colaboradores com `Super_ssn` nulo podem ser gerentes. A análise confirma:
 
- **James Borg** (SSN 888665555) — único com `Super_ssn NULL`, gerencia Headquarters
- **Franklin Wong** (SSN 333445555) — gerente de Research, reporta a Borg
- **Jennifer Wallace** (SSN 987654321) — gerente de Administration, reporta a Borg
 
**Conclusão:** há exatamente um colaborador sem gerente (o topo da hierarquia), o que é esperado e correto.
 
---
 
### 2.5 Verificação de departamentos sem gerente
 
Os três departamentos possuem `Mgr_ssn` preenchido:
 
| Departamento | Gerente |
|---|---|
| Research | Franklin Wong (333445555) |
| Administration | Jennifer Wallace (987654321) |
| Headquarters | James Borg (888665555) |
 
Nenhum departamento está sem gerente.
 
---
 
### 2.6 Verificação do número de horas dos projetos
 
- O campo `Hours` é `DECIMAL(3,1)`, permitindo valores como 32.5, 7.5, 40.0
- James Borg registra **0.0 horas** no projeto Reorganization (Pno 20) — mantido, pode indicar participação nominal
- Os demais registros possuem horas positivas (máximo 40.0h)
 
---
 
### 2.7 Separação de colunas complexas
 
A coluna `Address` contém múltiplas informações concatenadas (ex.: `731-Fondren-Houston-TX`). No Power Query, foi dividida por delimitador `-` gerando:
 
| Nova coluna | Exemplo |
|---|---|
| `Street_number` | 731 |
| `Street_name` | Fondren |
| `City` | Houston |
| `State` | TX |
 
---
 
### 2.8 Mesclagem de employee e departament
 
As tabelas `employee` e `departament` foram mescladas no Power Query usando `Dno` ↔ `Dnumber` com **Left Outer Join**, tendo `employee` como tabela base.
 
**Justificativa do Left Join:** garante que todos os colaboradores sejam mantidos mesmo que um `Dno` não encontre correspondência em `departament`. Colunas desnecessárias (`Mgr_ssn`, `Mgr_start_date`, `Dept_create_date`) foram removidas, mantendo apenas `Dname`.
 
---
 
### 2.9 Junção de colaboradores com nomes dos gerentes
 
A junção foi realizada via **self-join** no Power Query: a tabela `employee` foi mesclada com ela mesma, relacionando `Super_ssn` ↔ `Ssn`, expandindo as colunas `Fname` e `Lname` do lado do gerente.
 
**Query SQL equivalente utilizada para validação:**
 
```sql
SELECT
  e.Fname AS Employee_Fname,
  e.Lname AS Employee_Lname,
  m.Fname AS Manager_Fname,
  m.Lname AS Manager_Lname
FROM employee e
LEFT JOIN employee m ON e.Super_ssn = m.Ssn;
```
 
---
 
### 2.10 Mesclagem de Nome e Sobrenome
 
As colunas `Fname` e `Lname` foram mescladas no Power Query em uma única coluna `Name` usando espaço como delimitador.
 
Exemplo: `John` + `Smith` → `John Smith`
 
---
 
### 2.11 Mesclagem de Departamento e Localização
 
As colunas `Dname` e `Dlocation` foram mescladas gerando combinações únicas como:
 
- Research-Bellaire
- Research-Sugarland
- Research-Houston
- Administration-Stafford
- Headquarters-Houston
 
#### Por que usar Mesclar e não Atribuir?
 
**Mesclar (Merge Columns)** concatena os valores de duas colunas em uma nova coluna, produzindo uma combinação única por linha — exatamente o que se precisa para distinguir `Research-Houston` de `Headquarters-Houston`.
 
**Atribuir (Replace Values / Append)** simplesmente substituiria ou acrescentaria valores em uma coluna existente, sem criar a relação combinada departamento+localização. Isso não geraria identificadores únicos para cada par, impossibilitando a construção correta de uma dimensão no modelo estrela futuro.
 
---
 
### 2.12 Agrupamento: colaboradores por gerente
 
No Power Query, após o self-join, foi aplicado **Agrupar por** na coluna do gerente com operação **Contar Linhas**:
 
**Página Inicial → Agrupar por → coluna Gerente → Count Rows**
 
| Gerente | Qtd. Colaboradores |
|---|---|
| Franklin Wong | 3 |
| Jennifer Wallace | 2 |
| James Borg | 2 |
 
> James Borg aparece como gerente com 2 subordinados diretos (Wong e Wallace). Sua própria linha não entra no agrupamento pois `Super_ssn = NULL`.
 
---
 
### 2.13 Remoção de colunas desnecessárias
 
| Tabela | Colunas removidas |
|---|---|
| `employee` | Minit, Super_ssn (substituída por Gerente), Dno (substituída por Dname) |
| `departament` | Mgr_ssn, Mgr_start_date, Dept_create_date |
| `dept_locations` | Dnumber (após mesclagem) |
 
---
 
## 📊 Estrutura Final das Tabelas
 
Após todas as transformações:
 
| Tabela | Colunas principais |
|---|---|
| `employee` | Name, Ssn, Bdate, Street_number, Street_name, City, State, Sex, Salary, Gerente, Dname |
| `dept_location` | Dept_Location (combinação única departamento-localização) |
| `works_on` | Essn, Pno, Hours |
| `project` | Pname, Pnumber, Plocation, Dnum |
 
---
 
## 📁 Arquivos do Projeto
 
| Arquivo | Descrição |
|---|---|
| `script_bd_company.sql` | Script de criação das tabelas |
| `insercao_de_dados_e_queries_sql.sql` | Inserção de dados e queries de validação |
| `README.md` | Este documento |
 
---
 
## 🔗 Referências
 
- [Repositório do instrutor — julianazanelatto/power_bi_analyst](https://github.com/julianazanelatto/power_bi_analyst)
- [Documentação Power Query — Microsoft](https://learn.microsoft.com/pt-br/power-query/)
- [MySQL Flexible Server — Azure](https://learn.microsoft.com/pt-br/azure/mysql/flexible-server/)
