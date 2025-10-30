SELECT * FROM livros;
SELECT * FROM branch;
SELECT * FROM empregados;
SELECT * FROM status;
SELECT * FROM retorno;
SELECT * FROM membros;
SELECT * FROM livros_retirados;

-- Adicionar um valor diferente na aba de livros 
INSERT INTO livros (isbn, book_title, category, rental_price, status, author, publisher)
VALUES
('978-1-786-54721-3', 'The Silent Horizon', 'Classic', 5.00, 'Available', 'Clara Whitmore', 'Northbridge Press');

--Subindo um UPDATE para um membro 
UPDATE membros
SET member_address = '125 Oak St'
WHERE member_id = 'C103';

--Deletar um registro da tabela Status
DELETE FROM issued_status
WHERE   issued_id =   'IS121';

--Recuperar livros especificos publicadas por um funcionario
SELECT * FROM status
WHERE issued_emp_id = 'E101'

--Listar membros que retiraram mais de um livro
SELECT
    issued_emp_id,
    COUNT(*)
FROM  status
GROUP BY 1
HAVING COUNT(*) > 1

-- Criar uma tabela de resumo por livro (issued_books_per_book)
CREATE TABLE livros_retirados AS
SELECT b.isbn, b.book_title, COUNT(ist.issued_id) AS issue_count
FROM status as ist
JOIN livros as b
ON ist.issued_book_isbn = b.isbn
GROUP BY b.isbn, b.book_title;

--Selecionar apenas o gênero dos livros
SELECT * FROM livros
WHERE category = 'Classic';

-- Conferir valor do emprestimo de livros por categoria 
SELECT 
    b.category,
    SUM(b.rental_price),
    COUNT(*)
FROM 
status as ist
JOIN
livros as b
ON b.isbn = ist.issued_book_isbn
GROUP BY 1

--Membros registrados nos ultimos 180 dias 
SELECT * FROM membros
WHERE reg_date >= CURRENT_DATE - INTERVAL '180 days';

--Listar empregados e seus gerentes de acordo com sua branch

e1.emp_id,
e1.emp_name,e1.position,
e1.salary,
b.*,
e2.emp_name AS manager
FROM empregados AS e1
JOIN branch AS b ON e1.branch_id = b.branch_id    
JOIN empregados AS e2 ON e2.emp_id = b.manager_id;

-- Criar tabela de livros caros 
CREATE TABLE livros_caros AS
SELECT * FROM livros
WHERE rental_price > 7.00;

--Criar tabela livros_retornados
CREATE TABLE livro_retornado (
retorno_id VARCHAR(10) PRIMARY KEY,
expedicao_id VARCHAR(10),
data_retorno DATE,
qualidade_livro VARCHAR(15),
FOREIGN KEY (expedicao_id) REFERENCES status(issued_id)
);

CREATE OR REPLACE PROCEDURE add_retorno_livro(
p_return_id VARCHAR(10), 
p_issued_id VARCHAR(10), 
p_book_quality VARCHAR(10)
)
LANGUAGE plpgsql
AS $$
DECLARE
v_isbn VARCHAR(50);
v_book_name VARCHAR(80);
BEGIN
INSERT INTO livro_retornado(retorno_id, expedicao_id, data_retorno, qualidade_livro)
VALUES (p_return_id, p_issued_id, CURRENT_DATE, p_book_quality);
    

SELECT 
issued_book_isbn,
issued_book_name
INTO
v_isbn,
v_book_name
FROM status
WHERE issued_id = p_issued_id;
    

UPDATE livros
SET status = 'yes'
WHERE isbn = v_isbn;
 RAISE NOTICE 'Obrigado por retornar o livro: %', v_book_name;
END;
$$;


SELECT * FROM livros WHERE isbn = '978-0-307-58837-1';
SELECT * FROM status WHERE issued_book_isbn = '978-0-307-58837-1';
SELECT * FROM livro_retornado WHERE expedicao_id = 'IS135';


CALL add_retorno_livro('RS138', 'IS135', 'Good');
CALL add_retorno_livro('RS148', 'IS140', 'Good');

SELECT * FROM status as ist
LEFT JOIN
livro_retornado as lr
ON lr.expedicao_id = ist.issued_id
WHERE lr.retorno_id IS NULL;


-- criar um registro de performance
CREATE TABLE registro_branch AS
SELECT 
b.branch_id,
b.manager_id,
COUNT(ist.issued_id) AS number_book_issued,
COUNT(lr.retorno_id) AS number_of_book_return,
SUM(ls.rental_price) AS total_revenue
FROM status AS ist
JOIN empregados AS e
ON e.emp_id = ist.issued_emp_id
JOIN branch AS b
ON e.branch_id = b.branch_id
LEFT JOIN livro_retornado AS lr
ON lr.expedicao_id = ist.issued_id
JOIN livros AS ls
ON ist.issued_book_isbn = ls.isbn
GROUP BY b.branch_id, b.manager_id;
SELECT * FROM registro_branch;

-- 
CREATE TABLE membros_ativos AS SELECT * FROM membros
WHERE member_id IN (
SELECT DISTINCT issued_member_id   
FROM status 
WHERE issued_date >= CURRENT_DATE - INTERVAL '2 month'
);

SELECT * FROM membros_ativos;