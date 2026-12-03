DROP DATABASE IF EXISTS rotafood;
CREATE DATABASE rotafood
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE rotafood;

CREATE TABLE restaurante (
  id_restaurante INT          NOT NULL AUTO_INCREMENT,
  nome           VARCHAR(100) NOT NULL,
  CONSTRAINT pk_restaurante PRIMARY KEY (id_restaurante),
  CONSTRAINT uq_restaurante_nome UNIQUE (nome)
);

CREATE TABLE unidade (
  id_unidade       INT          NOT NULL AUTO_INCREMENT,
  id_restaurante   INT          NOT NULL,
  nome             VARCHAR(100) NOT NULL,
  logradouro       VARCHAR(120) NOT NULL,
  numero           VARCHAR(10)  NOT NULL,
  bairro           VARCHAR(60),
  cidade           VARCHAR(60)  NOT NULL,
  uf               CHAR(2)      NOT NULL,
  telefone         VARCHAR(15),
  hora_abertura    TIME         NOT NULL,
  hora_fechamento  TIME         NOT NULL,
  situacao         VARCHAR(15)  NOT NULL DEFAULT 'ATIVA',
  CONSTRAINT pk_unidade PRIMARY KEY (id_unidade),
  CONSTRAINT fk_unidade_restaurante FOREIGN KEY (id_restaurante)
    REFERENCES restaurante (id_restaurante),
  CONSTRAINT ck_unidade_situacao CHECK (situacao IN ('ATIVA','INDISPONIVEL','INATIVA'))
);

CREATE TABLE cliente (
  id_cliente       INT          NOT NULL AUTO_INCREMENT,
  nome             VARCHAR(100) NOT NULL,
  cpf              CHAR(11)     NOT NULL,
  data_nascimento  DATE,
  email            VARCHAR(120) NOT NULL,
  cidade           VARCHAR(60),
  CONSTRAINT pk_cliente PRIMARY KEY (id_cliente),
  CONSTRAINT uq_cliente_cpf   UNIQUE (cpf),
  CONSTRAINT uq_cliente_email UNIQUE (email)
);

CREATE TABLE cliente_telefone (
  id_telefone  INT         NOT NULL AUTO_INCREMENT,
  id_cliente   INT         NOT NULL,
  numero       VARCHAR(15) NOT NULL,
  tipo         VARCHAR(10) NOT NULL DEFAULT 'CELULAR',
  CONSTRAINT pk_cliente_telefone PRIMARY KEY (id_telefone),
  CONSTRAINT fk_telefone_cliente FOREIGN KEY (id_cliente)
    REFERENCES cliente (id_cliente) ON DELETE CASCADE,
  CONSTRAINT uq_telefone UNIQUE (id_cliente, numero)
);

CREATE TABLE endereco (
  id_endereco  INT          NOT NULL AUTO_INCREMENT,
  id_cliente   INT          NOT NULL,
  apelido      VARCHAR(30)  NOT NULL DEFAULT 'Casa',
  logradouro   VARCHAR(120) NOT NULL,
  numero       VARCHAR(10)  NOT NULL,
  bairro       VARCHAR(60),
  cidade       VARCHAR(60)  NOT NULL,
  uf           CHAR(2)      NOT NULL,
  cep          CHAR(8)      NOT NULL,
  referencia   VARCHAR(100),
  CONSTRAINT pk_endereco PRIMARY KEY (id_endereco),
  CONSTRAINT fk_endereco_cliente FOREIGN KEY (id_cliente)
    REFERENCES cliente (id_cliente) ON DELETE CASCADE
);

CREATE TABLE categoria (
  id_categoria  INT          NOT NULL AUTO_INCREMENT,
  nome          VARCHAR(50)  NOT NULL,
  comissao      DECIMAL(4,2) NOT NULL DEFAULT 12.00,
  CONSTRAINT pk_categoria PRIMARY KEY (id_categoria),
  CONSTRAINT uq_categoria_nome UNIQUE (nome)
);

CREATE TABLE produto (
  id_produto    INT           NOT NULL AUTO_INCREMENT,
  id_categoria  INT           NOT NULL,
  nome          VARCHAR(100)  NOT NULL,
  descricao     VARCHAR(200),
  preco         DECIMAL(8,2)  NOT NULL,
  situacao      VARCHAR(10)   NOT NULL DEFAULT 'ATIVO',
  CONSTRAINT pk_produto PRIMARY KEY (id_produto),
  CONSTRAINT fk_produto_categoria FOREIGN KEY (id_categoria)
    REFERENCES categoria (id_categoria),
  CONSTRAINT ck_produto_preco    CHECK (preco >= 0),
  CONSTRAINT ck_produto_situacao CHECK (situacao IN ('ATIVO','INATIVO'))
);

CREATE TABLE oferta (
  id_unidade     INT          NOT NULL,
  id_produto     INT          NOT NULL,
  preco          DECIMAL(8,2) NOT NULL,
  disponivel     TINYINT(1)   NOT NULL DEFAULT 1,
  tempo_preparo  INT          NOT NULL,
  CONSTRAINT pk_oferta PRIMARY KEY (id_unidade, id_produto),
  CONSTRAINT fk_oferta_unidade FOREIGN KEY (id_unidade) REFERENCES unidade (id_unidade),
  CONSTRAINT fk_oferta_produto FOREIGN KEY (id_produto) REFERENCES produto (id_produto),
  CONSTRAINT ck_oferta_preco  CHECK (preco >= 0),
  CONSTRAINT ck_oferta_tempo  CHECK (tempo_preparo > 0)
);

CREATE TABLE adicional (
  id_adicional  INT          NOT NULL AUTO_INCREMENT,
  nome          VARCHAR(60)  NOT NULL,
  CONSTRAINT pk_adicional PRIMARY KEY (id_adicional),
  CONSTRAINT uq_adicional_nome UNIQUE (nome)
);

CREATE TABLE oferta_adicional (
  id_unidade       INT          NOT NULL,
  id_produto       INT          NOT NULL,
  id_adicional     INT          NOT NULL,
  preco_adicional  DECIMAL(6,2) NOT NULL,
  CONSTRAINT pk_oferta_adicional PRIMARY KEY (id_unidade, id_produto, id_adicional),
  CONSTRAINT fk_oa_oferta FOREIGN KEY (id_unidade, id_produto)
    REFERENCES oferta (id_unidade, id_produto),
  CONSTRAINT fk_oa_adicional FOREIGN KEY (id_adicional)
    REFERENCES adicional (id_adicional)
);

CREATE TABLE entregador (
  id_entregador  INT          NOT NULL AUTO_INCREMENT,
  nome           VARCHAR(100) NOT NULL,
  veiculo        VARCHAR(15)  NOT NULL,
  telefone       VARCHAR(15),
  CONSTRAINT pk_entregador PRIMARY KEY (id_entregador),
  CONSTRAINT ck_entregador_veiculo CHECK (veiculo IN ('MOTO','BICICLETA','CARRO'))
);

CREATE TABLE pedido (
  id_pedido     INT           NOT NULL AUTO_INCREMENT,
  id_cliente    INT           NOT NULL,
  id_unidade    INT           NOT NULL,
  id_endereco   INT,
  data_pedido   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  situacao      VARCHAR(10)   NOT NULL DEFAULT 'ATIVO',
  taxa_entrega  DECIMAL(6,2)  NOT NULL DEFAULT 0,
  desconto      DECIMAL(6,2)  NOT NULL DEFAULT 0,
  valor_total   DECIMAL(9,2)  NOT NULL DEFAULT 0,
  CONSTRAINT pk_pedido PRIMARY KEY (id_pedido),
  CONSTRAINT fk_pedido_cliente  FOREIGN KEY (id_cliente)  REFERENCES cliente  (id_cliente),
  CONSTRAINT fk_pedido_unidade  FOREIGN KEY (id_unidade)  REFERENCES unidade  (id_unidade),
  CONSTRAINT fk_pedido_endereco FOREIGN KEY (id_endereco) REFERENCES endereco (id_endereco),
  CONSTRAINT ck_pedido_situacao CHECK (situacao IN ('ATIVO','CONCLUIDO','CANCELADO'))
);

CREATE TABLE item_pedido (
  id_pedido   INT          NOT NULL,
  id_produto  INT          NOT NULL,
  quantidade  INT          NOT NULL,
  preco       DECIMAL(8,2) NOT NULL,
  observacao  VARCHAR(150),
  CONSTRAINT pk_item_pedido PRIMARY KEY (id_pedido, id_produto),
  CONSTRAINT fk_item_pedido  FOREIGN KEY (id_pedido)  REFERENCES pedido  (id_pedido) ON DELETE CASCADE,
  CONSTRAINT fk_item_produto FOREIGN KEY (id_produto) REFERENCES produto (id_produto),
  CONSTRAINT ck_item_qtd CHECK (quantidade > 0)
);

CREATE TABLE pagamento (
  id_pagamento   INT          NOT NULL AUTO_INCREMENT,
  id_pedido      INT          NOT NULL,
  data_hora      DATETIME     NOT NULL,
  valor          DECIMAL(9,2) NOT NULL,
  meio           VARCHAR(10)  NOT NULL,
  situacao       VARCHAR(10)  NOT NULL DEFAULT 'PENDENTE',
  motivo_recusa  VARCHAR(100),
  CONSTRAINT pk_pagamento PRIMARY KEY (id_pagamento),
  CONSTRAINT fk_pagamento_pedido FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido),
  CONSTRAINT ck_pagamento_meio CHECK (meio IN ('PIX','CARTAO','DINHEIRO')),
  CONSTRAINT ck_pagamento_sit  CHECK (situacao IN ('PENDENTE','APROVADO','RECUSADO'))
);

CREATE TABLE entrega (
  id_entrega     INT           NOT NULL AUTO_INCREMENT,
  id_pedido      INT           NOT NULL,
  id_entregador  INT,
  retirada       DATETIME,
  prevista       DATETIME,
  entrega_real   DATETIME,
  distancia_km   DECIMAL(5,2),
  situacao       VARCHAR(20)   NOT NULL DEFAULT 'AGUARDANDO',
  CONSTRAINT pk_entrega PRIMARY KEY (id_entrega),
  CONSTRAINT uq_entrega_pedido UNIQUE (id_pedido),
  CONSTRAINT fk_entrega_pedido     FOREIGN KEY (id_pedido)     REFERENCES pedido (id_pedido),
  CONSTRAINT fk_entrega_entregador FOREIGN KEY (id_entregador) REFERENCES entregador (id_entregador)
);

CREATE TABLE avaliacao (
  id_avaliacao      INT          NOT NULL AUTO_INCREMENT,
  id_pedido         INT          NOT NULL,
  nota_restaurante  TINYINT      NOT NULL,
  nota_entregador   TINYINT,
  comentario        VARCHAR(200),
  data_avaliacao    DATE         NOT NULL,
  CONSTRAINT pk_avaliacao PRIMARY KEY (id_avaliacao),
  CONSTRAINT uq_avaliacao_pedido UNIQUE (id_pedido),
  CONSTRAINT fk_avaliacao_pedido FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido),
  CONSTRAINT ck_nota_rest CHECK (nota_restaurante BETWEEN 1 AND 5),
  CONSTRAINT ck_nota_entr CHECK (nota_entregador IS NULL OR nota_entregador BETWEEN 1 AND 5)
);

INSERT INTO restaurante (nome) VALUES
  ('Burger House'),
  ('Pizza Top'),
  ('Sushi Norte');

INSERT INTO unidade
  (id_restaurante, nome, logradouro, numero, bairro, cidade, uf, telefone, hora_abertura, hora_fechamento, situacao)
VALUES
  (1, 'Matriz',          'Rua das Flores',  '100', 'Centro',   'Sorocaba', 'SP', '1533331111', '18:00', '23:00', 'ATIVA'),
  (1, 'Campolim',        'Av. Ipanema',     '500', 'Campolim', 'Sorocaba', 'SP', '1533332222', '18:00', '23:30', 'ATIVA'),
  (2, 'Centro',          'Rua XV',          '45',  'Centro',   'Sorocaba', 'SP', '1532224444', '17:30', '23:30', 'ATIVA'),
  (2, 'Campinas',        'Av. Norte-Sul',   '900', 'Cambuí',   'Campinas', 'SP', '1932225555', '17:30', '23:30', 'ATIVA'),
  (3, 'Unidade Norte',   'Rua do Norte',    '12',  'Vila Hortência', 'Sorocaba', 'SP', '1531112222', '18:00', '22:00', 'INDISPONIVEL');

INSERT INTO cliente (nome, cpf, data_nascimento, email, cidade) VALUES
  ('João Silva',    '11122233344', '1998-05-10', 'joao@email.com',   'Sorocaba'),
  ('Maria Lima',    '55566677788', '2001-03-22', 'maria@email.com',  'Votorantim'),
  ('Carlos Reis',   '12345678901', '1995-11-02', 'carlos@email.com', 'Sorocaba'),
  ('Ana Paula',     '99988877766', NULL,         'ana@email.com',    'Itu'),
  ('Bruna Costa',   '22233344455', '1987-07-30', 'bruna@email.com',  'Sorocaba'),
  ('Rafael Nunes',  '33344455566', '1992-01-15', 'rafael@email.com', 'Sorocaba'),
  ('Tiago Prado',   '44455566677', '1999-09-09', 'tiago@email.com',  'Campinas'),
  ('Fernanda Dias', '66677788899', '2000-12-25', 'fer@email.com',    'Sorocaba');

INSERT INTO cliente_telefone (id_cliente, numero, tipo) VALUES
  (1, '15999990000', 'CELULAR'),
  (1, '15988880000', 'CELULAR'),
  (2, '15988887777', 'CELULAR'),
  (3, '15977776666', 'CELULAR'),
  (6, '15966665555', 'CELULAR');

INSERT INTO endereco (id_cliente, apelido, logradouro, numero, bairro, cidade, uf, cep, referencia) VALUES
  (1, 'Casa',     'Rua das Flores', '123', 'Centro',        'Sorocaba',  'SP', '18000000', 'Portão azul'),
  (1, 'Trabalho', 'Av. Brasil',     '10',  'Centro',        'Sorocaba',  'SP', '18000001', 'Prédio comercial'),
  (2, 'Casa',     'Rua A',          '50',  'Jardim Europa', 'Votorantim','SP', '18110000', NULL),
  (3, 'Casa',     'Rua B',          '89',  'Campolim',      'Sorocaba',  'SP', '18048000', NULL),
  (4, 'Casa',     'Rua C',          '7',   'Centro',        'Itu',       'SP', '13300000', NULL),
  (5, 'Casa',     'Rua D',          '300', 'Éden',          'Sorocaba',  'SP', '18103000', NULL),
  (6, 'Casa',     'Rua E',          '15',  'Mangal',        'Sorocaba',  'SP', '18040000', NULL),
  (7, 'Casa',     'Rua F',          '88',  'Cambuí',        'Campinas',  'SP', '13024000', NULL);

INSERT INTO categoria (nome, comissao) VALUES
  ('Lanches',  12.00),
  ('Bebidas',   8.00),
  ('Pizzas',   15.00),
  ('Japonesa', 14.00);

INSERT INTO produto (id_categoria, nome, descricao, preco, situacao) VALUES
  (1, 'Burger Clássico',      'Hambúrguer com queijo',  32.90, 'ATIVO'),
  (1, 'X-Bacon',              'Hambúrguer com bacon',   38.90, 'ATIVO'),
  (1, 'X-Salada',             'Hambúrguer com salada',  29.90, 'ATIVO'),
  (1, 'Batata Frita',         'Porção individual',      12.00, 'ATIVO'),
  (2, 'Refrigerante lata',    '350ml',                   6.50, 'ATIVO'),
  (2, 'Suco natural',         '400ml',                   9.00, 'ATIVO'),
  (2, 'Água mineral',         NULL,                      4.00, 'ATIVO'),
  (3, 'Pizza meia mussarela', 'Média',                  54.00, 'ATIVO'),
  (3, 'Pizza Calabresa',      'Média',                  58.00, 'ATIVO'),
  (3, 'Pizza Portuguesa',     'Média',                  62.00, 'ATIVO'),
  (4, 'Combo 20 peças',       'Sushi variado',          72.50, 'ATIVO'),
  (4, 'Temaki salmão',        'Unidade',                28.00, 'INATIVO');

INSERT INTO oferta (id_unidade, id_produto, preco, disponivel, tempo_preparo) VALUES

  (1, 1, 32.90, 1, 20), (1, 2, 38.90, 1, 22), (1, 3, 29.90, 1, 18), (1, 4, 12.00, 1, 10),
  (1, 5,  6.50, 1,  1), (1, 6,  9.00, 1,  5), (1, 7,  4.00, 1,  1),

  (2, 1, 34.90, 1, 20), (2, 2, 39.90, 1, 22), (2, 4, 12.00, 1, 10), (2, 5,  7.00, 1, 1),

  (3, 8, 54.00, 1, 35), (3, 9, 58.00, 1, 35), (3, 10, 62.00, 1, 38), (3, 5, 6.50, 1, 1), (3, 6, 9.00, 1, 5),

  (4, 8, 56.00, 1, 35), (4, 9, 60.00, 1, 35), (4, 5,  7.00, 1, 1),

  (5, 11, 72.50, 0, 40), (5, 12, 28.00, 0, 15);

INSERT INTO adicional (nome) VALUES ('Queijo extra'), ('Bacon'), ('Molho especial');

INSERT INTO oferta_adicional (id_unidade, id_produto, id_adicional, preco_adicional) VALUES
  (1, 1, 1, 4.00), (1, 1, 2, 6.00), (1, 1, 3, 3.00),
  (2, 1, 1, 4.50),
  (1, 2, 1, 4.00);

INSERT INTO entregador (nome, veiculo, telefone) VALUES
  ('Rafael Moto', 'MOTO',      '15911110000'),
  ('Carla Bike',  'BICICLETA', '15922220000'),
  ('Diego Souza', 'MOTO',      '15933330000');

INSERT INTO pedido (id_cliente, id_unidade, id_endereco, data_pedido, situacao, taxa_entrega, desconto) VALUES
  (1, 1, 1, '2026-08-10 19:20:00', 'CONCLUIDO', 6.90, 0.00),
  (1, 1, 2, '2026-08-10 20:05:00', 'CONCLUIDO', 6.90, 0.00),
  (2, 3, 3, '2026-08-11 20:15:00', 'CONCLUIDO', 7.50, 7.50),
  (3, 3, 4, '2026-08-11 19:40:00', 'CANCELADO', 7.50, 0.00),
  (4, 2, 5, '2026-09-02 18:45:00', 'ATIVO',     6.00, 0.00),
  (5, 4, 6, '2026-09-03 21:00:00', 'CONCLUIDO', 9.00, 0.00),
  (2, 3, 3, '2026-09-05 20:30:00', 'CONCLUIDO', 7.50, 0.00),
  (6, 1, 7, '2026-09-06 12:30:00', 'ATIVO',     6.90, 0.00),
  (1, 2, 1, '2026-09-10 19:00:00', 'CONCLUIDO', 6.00, 5.00),
  (4, 3, 5, '2026-09-12 20:10:00', 'CONCLUIDO', 7.50, 0.00),
  (7, 4, 8, '2026-09-14 19:50:00', 'CANCELADO', 9.00, 0.00),
  (6, 1, 7, '2026-09-15 20:20:00', 'CONCLUIDO', 6.90, 0.00);

INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco, observacao) VALUES
  (1,  1, 1, 32.90, 'sem cebola'),
  (1,  5, 2,  6.50, NULL),
  (2,  2, 1, 38.90, 'molho à parte'),
  (2,  4, 1, 12.00, NULL),
  (3,  8, 1, 54.00, NULL),
  (3,  5, 1,  6.50, NULL),
  (4,  9, 1, 58.00, NULL),
  (5,  1, 2, 34.90, 'sem cebola'),
  (5,  5, 2,  7.00, NULL),
  (6,  8, 1, 56.00, NULL),
  (6,  9, 1, 60.00, NULL),
  (7, 10, 1, 62.00, NULL),
  (7,  6, 2,  9.00, NULL),
  (8,  3, 1, 29.90, NULL),
  (8,  7, 1,  4.00, NULL),
  (9,  2, 1, 39.90, NULL),
  (9,  4, 2, 12.00, NULL),
  (10, 9, 2, 58.00, NULL),
  (11, 8, 1, 56.00, NULL),
  (12, 1, 1, 32.90, NULL),
  (12, 6, 1,  9.00, NULL);

UPDATE pedido p
   SET p.valor_total = (SELECT SUM(i.quantidade * i.preco)
                          FROM item_pedido i
                         WHERE i.id_pedido = p.id_pedido)
                       + p.taxa_entrega - p.desconto
 WHERE p.id_pedido > 0;

INSERT INTO pagamento (id_pedido, data_hora, valor, meio, situacao, motivo_recusa) VALUES
  (1, '2026-08-10 19:21:00', 52.80, 'PIX',    'APROVADO', NULL),
  (2, '2026-08-10 20:07:00', 57.80, 'CARTAO', 'APROVADO', NULL),
  (3, '2026-08-11 20:16:00', 60.50, 'CARTAO', 'RECUSADO', 'Limite insuficiente'),
  (3, '2026-08-11 20:19:00', 60.50, 'PIX',    'APROVADO', NULL),
  (6, '2026-09-03 21:01:00', 125.00,'PIX',    'APROVADO', NULL),
  (9, '2026-09-10 19:02:00', 64.90, 'CARTAO', 'APROVADO', NULL);

INSERT INTO entrega (id_pedido, id_entregador, retirada, prevista, entrega_real, distancia_km, situacao) VALUES
  (1, 1, '2026-08-10 19:45:00', '2026-08-10 20:05:00', '2026-08-10 20:02:00', 4.2, 'ENTREGUE'),
  (2, 1, '2026-08-10 20:30:00', '2026-08-10 20:50:00', '2026-08-10 21:05:00', 5.1, 'ENTREGUE COM ATRASO'),
  (3, 3, '2026-08-11 20:50:00', '2026-08-11 21:10:00', '2026-08-11 21:08:00', 5.0, 'ENTREGUE'),
  (5, 2, NULL, '2026-09-02 19:30:00', NULL, 3.5, 'AGUARDANDO');

INSERT INTO avaliacao (id_pedido, nota_restaurante, nota_entregador, comentario, data_avaliacao) VALUES
  (1, 5, 5, 'Chegou quente',     '2026-08-10'),
  (2, 4, 2, 'Atrasou um pouco',  '2026-08-10'),
  (3, 3, 4, 'Pedido ok',         '2026-08-11');

UPDATE oferta
   SET preco = ROUND(preco * 1.10, 2)
 WHERE id_unidade = 3 AND id_produto = 8;

UPDATE unidade SET situacao = 'INDISPONIVEL' WHERE id_unidade = 4;
UPDATE unidade SET situacao = 'ATIVA'        WHERE id_unidade = 4;

UPDATE unidade SET telefone = '1533339999' WHERE id_unidade = 2;

INSERT INTO produto (id_categoria, nome, preco) VALUES (1, 'Produto Cadastrado Errado', 1.00);
DELETE FROM produto WHERE nome = 'Produto Cadastrado Errado' AND id_produto > 12;

UPDATE produto SET situacao = 'INATIVO' WHERE id_produto = 7;
UPDATE produto SET situacao = 'ATIVO'   WHERE id_produto = 7;

ALTER TABLE unidade ADD COLUMN descricao VARCHAR(150);

ALTER TABLE produto ADD COLUMN campo_teste VARCHAR(20);
ALTER TABLE produto DROP COLUMN campo_teste;

UPDATE unidade SET descricao = 'Unidade principal, atende o Centro' WHERE id_unidade = 1;

SELECT * FROM cliente;
SELECT nome, email FROM cliente;
SELECT * FROM unidade WHERE situacao = 'ATIVA';
SELECT * FROM produto WHERE preco > 30;
SELECT DISTINCT nome FROM categoria;
SELECT * FROM cliente ORDER BY nome;
SELECT * FROM produto ORDER BY preco DESC LIMIT 5;

SELECT * FROM cliente  WHERE cidade = 'Sorocaba';
SELECT * FROM produto  WHERE preco BETWEEN 20 AND 50;
SELECT * FROM pedido   WHERE data_pedido > '2026-09-01';
SELECT * FROM unidade  WHERE cidade IN ('Sorocaba', 'Campinas');
SELECT * FROM produto  WHERE nome LIKE '%Burger%';
SELECT * FROM produto  WHERE descricao IS NULL;

SELECT p.nome, c.nome AS categoria
  FROM produto p
  JOIN categoria c ON c.id_categoria = p.id_categoria
 WHERE p.situacao = 'ATIVO'
   AND (c.nome = 'Lanches' OR c.nome = 'Bebidas');

SELECT COUNT(*) FROM cliente, pedido;

SELECT c.nome, p.id_pedido
  FROM cliente c, pedido p
 WHERE c.id_cliente = p.id_cliente;

SELECT c.nome AS cliente, p.id_pedido, u.nome AS unidade
  FROM cliente c
  JOIN pedido  p ON p.id_cliente = c.id_cliente
  JOIN unidade u ON u.id_unidade = p.id_unidade
 WHERE p.situacao = 'ATIVO'
 ORDER BY c.nome;

SELECT c.nome, p.id_pedido, p.valor_total
  FROM cliente c
  INNER JOIN pedido p ON p.id_cliente = c.id_cliente;

SELECT c.nome, p.id_pedido
  FROM cliente c
  LEFT JOIN pedido p ON p.id_cliente = c.id_cliente;

SELECT c.nome
  FROM cliente c
  LEFT JOIN pedido p ON p.id_cliente = c.id_cliente
 WHERE p.id_pedido IS NULL;

SELECT p.id_pedido, c.nome AS cliente, pr.nome AS produto,
       i.quantidade, i.preco, i.quantidade * i.preco AS subtotal
  FROM pedido p
  JOIN cliente c      ON c.id_cliente = p.id_cliente
  JOIN item_pedido i  ON i.id_pedido  = p.id_pedido
  JOIN produto pr     ON pr.id_produto = i.id_produto
 ORDER BY p.id_pedido;

SELECT r.nome AS restaurante, u.nome AS unidade, pr.nome AS produto, o.preco, o.tempo_preparo
  FROM oferta o
  JOIN unidade u      ON u.id_unidade = o.id_unidade
  JOIN restaurante r  ON r.id_restaurante = u.id_restaurante
  JOIN produto pr     ON pr.id_produto = o.id_produto
 WHERE o.disponivel = 1
 ORDER BY r.nome, u.nome, pr.nome;

SELECT id_pedido, valor_total
  FROM pedido
 WHERE valor_total > (SELECT AVG(valor_total) FROM pedido);

SELECT nome FROM cliente
 WHERE id_cliente IN (SELECT id_cliente FROM pedido);

SELECT pr.nome FROM produto pr
 WHERE NOT EXISTS (SELECT 1 FROM item_pedido i WHERE i.id_produto = pr.id_produto);

SELECT COUNT(*) AS qtd_clientes FROM cliente;
SELECT COUNT(*) AS qtd_pedidos,
       MIN(valor_total) AS menor, MAX(valor_total) AS maior,
       AVG(valor_total) AS media, SUM(valor_total) AS total
  FROM pedido;

SELECT SUM(valor_total) AS total_concluidos FROM pedido WHERE situacao = 'CONCLUIDO';
SELECT SUM(valor_total) AS total_cancelados FROM pedido WHERE situacao = 'CANCELADO';
SELECT AVG(valor_total) AS media_ativos     FROM pedido WHERE situacao = 'ATIVO';

SELECT situacao, COUNT(*) AS qtd
  FROM pedido
 GROUP BY situacao
 ORDER BY qtd DESC;

SELECT c.nome, COUNT(p.id_pedido) AS qtd_pedidos
  FROM cliente c
  JOIN pedido p ON p.id_cliente = c.id_cliente
 GROUP BY c.id_cliente, c.nome
 ORDER BY qtd_pedidos DESC;

SELECT c.nome, COUNT(p.id_pedido) AS qtd_pedidos
  FROM cliente c
  LEFT JOIN pedido p ON p.id_cliente = c.id_cliente
 GROUP BY c.id_cliente, c.nome
 ORDER BY qtd_pedidos DESC;

SELECT u.nome AS unidade, SUM(p.valor_total) AS faturamento
  FROM pedido p
  JOIN unidade u ON u.id_unidade = p.id_unidade
 WHERE p.situacao = 'CONCLUIDO'
 GROUP BY u.id_unidade, u.nome;

SELECT u.nome AS unidade, SUM(p.valor_total) AS faturamento
  FROM pedido p
  JOIN unidade u ON u.id_unidade = p.id_unidade
 WHERE p.situacao = 'CONCLUIDO'
 GROUP BY u.id_unidade, u.nome
HAVING SUM(p.valor_total) > 100;

SELECT r.nome AS restaurante, u.nome AS unidade,
       COUNT(p.id_pedido) AS qtd_concluidos,
       SUM(p.valor_total) AS valor_total
  FROM pedido p
  JOIN unidade u     ON u.id_unidade = p.id_unidade
  JOIN restaurante r ON r.id_restaurante = u.id_restaurante
 WHERE p.situacao = 'CONCLUIDO'
 GROUP BY r.id_restaurante, r.nome, u.id_unidade, u.nome
HAVING COUNT(p.id_pedido) >= 2
 ORDER BY valor_total DESC;

CREATE VIEW vw_clientes_atendimento AS
SELECT c.id_cliente, c.nome, c.email, t.numero AS telefone, c.cidade
  FROM cliente c
  LEFT JOIN cliente_telefone t ON t.id_cliente = c.id_cliente;

SELECT * FROM vw_clientes_atendimento WHERE cidade = 'Sorocaba';

CREATE VIEW vw_catalogo_ativo AS
SELECT id_produto, nome, descricao, preco
  FROM produto
 WHERE situacao = 'ATIVO';

SELECT * FROM vw_catalogo_ativo WHERE preco BETWEEN 10 AND 40 ORDER BY nome;

CREATE VIEW vw_pedidos_detalhados AS
SELECT p.id_pedido, c.nome AS cliente, u.nome AS unidade,
       p.data_pedido, p.situacao, p.valor_total
  FROM pedido p
  JOIN cliente c ON c.id_cliente = p.id_cliente
  JOIN unidade u ON u.id_unidade = p.id_unidade;

SELECT * FROM vw_pedidos_detalhados WHERE situacao = 'ATIVO';

CREATE VIEW vw_relatorio_unidades AS
SELECT u.id_unidade, u.nome AS unidade,
       COUNT(p.id_pedido) AS qtd_pedidos,
       COALESCE(SUM(p.valor_total), 0) AS valor_total,
       COALESCE(AVG(p.valor_total), 0) AS valor_medio
  FROM unidade u
  LEFT JOIN pedido p ON p.id_unidade = u.id_unidade
 GROUP BY u.id_unidade, u.nome;

SELECT * FROM vw_relatorio_unidades ORDER BY valor_total DESC;

CREATE VIEW vw_painel_publico AS
SELECT r.nome AS restaurante, u.nome AS unidade, u.cidade,
       u.hora_abertura, u.hora_fechamento
  FROM unidade u
  JOIN restaurante r ON r.id_restaurante = u.id_restaurante
 WHERE u.situacao = 'ATIVA';

SELECT * FROM vw_painel_publico;

CREATE VIEW vw_pedidos_ativos AS
SELECT id_pedido, id_cliente, id_unidade, data_pedido, situacao, valor_total
  FROM pedido
 WHERE situacao = 'ATIVO'
  WITH CHECK OPTION;

CREATE VIEW vw_dashboard_unidades AS
SELECT r.nome AS restaurante, u.nome AS unidade,
       COUNT(p.id_pedido) AS qtd_concluidos,
       COALESCE(SUM(p.valor_total), 0) AS valor_total
  FROM unidade u
  JOIN restaurante r ON r.id_restaurante = u.id_restaurante
  LEFT JOIN pedido p ON p.id_unidade = u.id_unidade AND p.situacao = 'CONCLUIDO'
 GROUP BY r.id_restaurante, r.nome, u.id_unidade, u.nome;

SELECT * FROM vw_dashboard_unidades ORDER BY valor_total DESC;
