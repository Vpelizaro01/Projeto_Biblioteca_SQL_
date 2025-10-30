-- Pequeno projeto de gerenciamento pensado em uma biblioteca

-- criar tabela "Branch"
DROP TABLE IF EXISTS branch;
CREATE TABLE branch(
branch_id VARCHAR (30) PRIMARY KEY,
manager_id VARCHAR (30),
branch_address VARCHAR (60),
contact_no VARCHAR (30)
);

-- Criar tabel empegrados
DROP TABLE IF EXISTS empregados;
CREATE TABLE empregados (
emp_id VARCHAR (30) PRIMARY KEY,
emp_name VARCHAR (35) ,
position VARCHAR (35) ,
salary INT,
branch_id VARCHAR (15) 
);

-- Criar tabela livros
DROP TABLE IF EXISTS livros;
CREATE TABLE livros (
isbn VARCHAR (30) PRIMARY KEY,
book_title VARCHAR (75),
category VARCHAR (30),
rental_price FLOAT,
status VARCHAR (15),
author  VARCHAR (30),
publisher VARCHAR (30)
);

-- Criar tabela membros 
DROP TABLE IF EXISTS membros;
CREATE TABLE membros(
member_id VARCHAR(30) PRIMARY KEY,
member_name VARCHAR(10),
member_address VARCHAR(75),
reg_date DATE
);

ALTER TABLE membros 
ALTER COLUMN member_name TYPE VARCHAR (30)

-- Criar tabela status
DROP TABLE IF EXISTS status;
CREATE TABLE status(
issued_id VARCHAR(10) PRIMARY KEY,
issued_member_id VARCHAR(10),
issued_book_name VARCHAR(75),
issued_date DATE,
issued_book_isbn VARCHAR (30),
issued_emp_id VARCHAR(10)
);

-- Criar tabela de retorno de emprestimo 

DROP TABLE IF EXISTS retorno;
CREATE TABLE retorno(
return_id VARCHAR(10) PRIMARY KEY,
issued_id VARCHAR(10),
return_book_name VARCHAR(75),
return_date DATE,
return_book_isbn VARCHAR(20)
);

ALTER TABLE retorno
ALTER COLUMN return_id TYPE VARCHAR (50)

ALTER COLUMN issued_id TYPE VARCHAR 
-- FK : Membros
ALTER TABLE status
ADD CONSTRAINT foreign_membros
FOREIGN KEY ( issued_member_id )
REFERENCES membros( member_id );

-- FK : Livros
ALTER TABLE status
ADD CONSTRAINT foreign_livros
FOREIGN KEY ( issued_book_isbn )
REFERENCES livros( isbn );

-- FK : Empregados
ALTER TABLE status
ADD CONSTRAINT foreign_empregados
FOREIGN KEY ( issued_emp_id )
REFERENCES empregados( emp_id );

-- FK : Branch
ALTER TABLE empregados
ADD CONSTRAINT foreign_branch
FOREIGN KEY ( branch_id )
REFERENCES branch( branch_id );

-- FK : Retorno
ALTER TABLE retorno
ADD CONSTRAINT foreign_retorno
FOREIGN KEY ( issued_id )
REFERENCES status( issued_id);
--