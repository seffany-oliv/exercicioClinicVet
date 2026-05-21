-- ====================================================================================
-- ATIVIDADE PRÁTICA — Normalização de Banco de Dados
-- Contexto: Sistema de Clínica Veterinária
-- SENAI "A. Jacob Lafer" · Técnico em Desenvolvimento de Sistemas
-- ====================================================================================

-- ====================================================================================
-- PONTO DE PARTIDA — Execute este bloco para iniciar a atividade
-- ====================================================================================

CREATE DATABASE clinica_vet;
USE clinica_vet;

CREATE TABLE atendimento_bruto (
    id_atend      INT,
    animal        VARCHAR(50),
    dono_nome     VARCHAR(100),
    dono_tel      VARCHAR(20),
    veterinario   VARCHAR(100),
    setor_vet     VARCHAR(50),
    procedimentos VARCHAR(200), -- ex: 'Vacina,Banho'
    qtds          VARCHAR(100)  -- ex: '1,1'
);

INSERT INTO atendimento_bruto VALUES
    (1, 'Rex',     'Joao Silva',  '9111-0001', 'Dra. Ana',  'Cirurgia', 'Vacina,Banho', '1,1'),
    (2, 'Miau',    'Maria Costa', '9222-0002', 'Dr. Pedro', 'Clinica',  'Consulta',     '1'),
    (3, 'Bolinha', 'Joao Silva',  '9111-0001', 'Dr. Pedro', 'Clinica',  'Vacina,Exame', '2,1'),
    (4, 'Toto',    'Ana Souza',   '9333-0003', 'Dra. Ana',  'Cirurgia', 'Cirurgia',     '1');

-- Visualize os dados antes de começar:
SELECT * FROM atendimento_bruto;


-- ====================================================================================
-- Q1 — IDENTIFICANDO OS PROBLEMAS (0FN)
-- Analise a tabela acima e responda nos comentários abaixo
-- ====================================================================================

-- a) Qual coluna possui múltiplos valores numa mesma célula? Por que isso é um problema?
--
-- R: a colunaq 1 e a 3, porque o banco de dados não consegue interpretar corretamente os dados, dificultando consultas, atualizações e integridade dos dados.


-- b) Cite dois dados que aparecem repetidos em mais de uma linha.
--    O que pode acontecer se um desses dados mudar?
--
-- R: vacina e banho.Se um desses dados mudar, será necessário atualizar todas as linhas que contêm esse valor, o que pode levar a inconsistências e erros de integridade dos dados.


-- c) Quais são as três anomalias que uma tabela desnormalizada pode causar?
--    Dê um exemplo de cada uma usando a tabela acima.
--
-- Anomalia de Inserção:  Não é possível inserir um novo procedimento sem informar os outros dados do atendimento.
--
-- Anomalia de Atualização:  Se o nome do dono mudar, é necessário atualizar todas as linhas que contêm esse valor.
--
-- Anomalia de Exclusão:  Se um atendimento for excluído, os dados do dono também serão perdidos.

-- ====================================================================================
-- Q2 — APLICANDO A 1FN (Atomicidade)
-- Objetivo: eliminar múltiplos valores em uma mesma célula
-- Cada procedimento deve ocupar uma linha separada
-- Defina também a chave primária (dica: ela será composta)
-- ====================================================================================

CREATE TABLE atendimento_1fn (
    -- Complete as colunas abaixo:
    id_atend     INT,
    dono      VARCHAR(100),
    dono_tel VARCHAR(20),
    animal       VARCHAR(50),
    veterinario  VARCHAR(100),
    setor_vet    VARCHAR(50),
    procedimento VARCHAR(80),
    qtds   INT,

    PRIMARY KEY (id_atend, procedimento) -- Qual é a chave primária? Por que é composta?
);

-- Escreva os INSERTs (ao menos 4 linhas, expandindo os procedimentos em linhas separadas):
INSERT INTO atendimento_1fn VALUES
    (1, 'Joao Silva', '9111-0001', 'Rex', 'Dra. Ana', 'Cirurgia', 'Vacina', 1),
    (1, 'Joao Silva', '9111-0001', 'Rex', 'Dra. Ana', 'Cirurgia', 'Banho', 1),
    (2, 'Maria Costa', '9222-0002', 'Miau', 'Dr. Pedro', 'Clinica', 'Consulta', 1),
    (3, 'Joao Silva', '9111-0001', 'Bolinha', 'Dr. Pedro', 'Clinica', 'Vacina', 2),
    (3, 'Joao Silva', '9111-0001', 'Bolinha', 'Dr. Pedro', 'Clinica', 'Exame', 1),
    (4, 'Ana Souza', '9333-0003', 'Toto', 'Dra. Ana', 'Cirurgia', 'Cirurgia', 1);

-- Por que a chave primária é composta?
-- R: porque um atendimento pode ter múltiplos procedimentos, então é necessário usar tanto o id_atend quanto o procedimento para identificar unicamente cada linha.


-- ====================================================================================
-- Q3 — APLICANDO A 2FN (Dependências Parciais)
-- Objetivo: todo atributo não-chave deve depender da chave primária INTEIRA
-- Separe os dados em tabelas específicas eliminando as dependências parciais
--
-- Pense: quais colunas dependem APENAS do id_atend (e não do procedimento)?
--   R: 
-- ====================================================================================

-- TABELA: _______________ (dados do dono do animal)
CREATE TABLE dono (
    id_dono  INT AUTO_INCREMENT PRIMARY KEY,
    nome     VARCHAR(100),
    telefone VARCHAR(20)
);

-- TABELA: atendimento (dados do atendimento — ainda com redundância, será corrigida na 3FN)
CREATE TABLE atendimento (
    id_atend INT AUTO_INCREMENT PRIMARY KEY,
    id_dono  INT,
    animal       VARCHAR(50),
    veterinario  VARCHAR(100),
    setor_vet    VARCHAR(50),

    FOREIGN KEY (id_dono) REFERENCES dono(id_dono)
);

-- TABELA: _______________ (cada procedimento de um atendimento)
CREATE TABLE procedimento (
    id_proc INT AUTO_INCREMENT PRIMARY KEY,
    id_atend INT,
    procedimento VARCHAR(80),
    qtds INT,

    FOREIGN KEY (id_atend) REFERENCES atendimento(id_atend)
);

-- Insira os dados nas tabelas criadas acima:

INSERT INTO dono (nome, telefone) VALUES
    ('Joao Silva', '9111-0001'),
    ('Maria Costa', '9222-0002'),
    ('Ana Souza', '9333-0003');

 INSERT INTO atendimento (id_dono, animal, veterinario, setor_vet) VALUES
    (1, 'Rex', 'Dra. Ana', 'Cirurgia'),
    (2, 'Miau', 'Dr. Pedro', 'Clinica'),
    (1, 'Bolinha', 'Dr. Pedro', 'Clinica'),
    (3, 'Toto', 'Dra. Ana', 'Cirurgia');

 INSERT INTO procedimento (id_atend, procedimento, qtds) VALUES
    (1, 'Vacina', 1),
    (1, 'Banho', 1),
    (2, 'Consulta', 1),
    (3, 'Vacina', 2),
    (3, 'Exame', 1),
    (4, 'Cirurgia', 1);


-- ====================================================================================
-- Q4 — APLICANDO A 3FN (Dependências Transitivas)
-- Objetivo: nenhum atributo não-chave pode depender de outro atributo não-chave
-- Formato: A → B → C (C deve sair para uma nova tabela)
--
-- a) Qual dependência transitiva existe na tabela atendimento? Escreva no formato A → B → C:
--    R:  __________  →  __________  →  __________
--
-- b) Qual nova tabela você vai criar para resolver isso?
--    R: 
-- ====================================================================================

-- c) Crie a nova tabela:
CREATE TABLE veterinario  (
    id_vet INT AUTO_INCREMENT PRIMARY KEY,
    nome   VARCHAR(100),
    setor  VARCHAR(50)
);

-- Ajuste a tabela atendimento removendo as colunas redundantes e adicionando a FK:
ALTER TABLE atendimento
    DROP COLUMN veterinario,
    DROP COLUMN setor_vet,
    ADD COLUMN id_vet INT,
    ADD FOREIGN KEY (id_vet) REFERENCES veterinario(id_vet);

-- INSERINDO VETERINÁRIOS
INSERT INTO veterinario (nome, setor) VALUES
    ('Dra. Ana',  'Cirurgia'), -- id_vet = 1
    ('Dr. Pedro', 'Clinica');  -- id_vet = 2

-- ATUALIZANDO OS ATENDIMENTOS
-- Relacionando cada atendimento ao veterinário correto
UPDATE atendimento
SET id_vet = 1               -- Dra. Ana
WHERE id_atend IN (1, 4);

UPDATE atendimento
SET id_vet = 2               -- Dr. Pedro
WHERE id_atend IN (2, 3);


-- ====================================================================================
-- CONSULTA FINAL
-- Reconstrói os dados originais usando as 4 tabelas normalizadas
-- JOIN entre: atendimento, dono, veterinario e item_atend
-- ====================================================================================

SELECT
    a.id_atend,
    a.animal,
    d.nome        AS dono,
    v.nome        AS veterinario,
    v.setor,
    ia.procedimento,
    ia.quantidade
FROM atendimento a
JOIN dono d
    ON a.id_dono = d.id_dono
JOIN veterinario v
    ON a.id_vet = v.id_vet
JOIN procedimento ia
    ON ia.id_atend = a.id_atend
ORDER BY a.id_atend;

-- ====================================================================================
-- RESULTADO ESPERADO DA CONSULTA:
--
-- id_atend | animal  | dono         | veterinario | setor    | procedimento | quantidade
-- ---------+---------+--------------+-------------+----------+--------------+-----------
--     1    | Rex     | Joao Silva   | Dra. Ana    | Cirurgia | Vacina       |     1
--     1    | Rex     | Joao Silva   | Dra. Ana    | Cirurgia | Banho        |     1
--     2    | Miau    | Maria Costa  | Dr. Pedro   | Clinica  | Consulta     |     1
--     3    | Bolinha | Joao Silva   | Dr. Pedro   | Clinica  | Vacina       |     2
--     3    | Bolinha | Joao Silva   | Dr. Pedro   | Clinica  | Exame        |     1
--     4    | Toto    | Ana Souza    | Dra. Ana    | Cirurgia | Cirurgia     |     1
--
-- Com a 3FN aplicada:
-- • Mudar o setor da Dra. Ana exige alterar apenas 1 linha (na tabela veterinario)
-- • Não há mais redundâncias de dados
-- • Nenhuma anomalia de inserção, atualização ou exclusão
-- ====================================================================================