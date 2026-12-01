DROP DATABASE IF EXISTS smart_barber;

CREATE DATABASE smart_barber
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE smart_barber;

CREATE TABLE barbearias (
    id_barbearia INT AUTO_INCREMENT PRIMARY KEY,
    nome_fantasia VARCHAR(100) NOT NULL,
    cnpj CHAR(14) UNIQUE NOT NULL,
    ativa BOOLEAN NOT NULL DEFAULT TRUE,
    data_cadastro DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    id_barbearia INT NULL,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    cpf CHAR(11) UNIQUE NOT NULL,
    senha VARCHAR(100) NOT NULL,
    perfil ENUM('admin', 'dono', 'barbeiro', 'cliente') NOT NULL,

    UNIQUE (id_usuario, id_barbearia),
    FOREIGN KEY (id_barbearia) REFERENCES barbearias(id_barbearia)
);

CREATE TABLE servicos (
    id_servico INT AUTO_INCREMENT PRIMARY KEY,
    id_barbearia INT NOT NULL,
    descricao VARCHAR(100) NOT NULL,
    preco_base DECIMAL(10,2) NOT NULL,
    duracao_min INT NOT NULL DEFAULT 30,

    UNIQUE (id_servico, id_barbearia),
    FOREIGN KEY (id_barbearia) REFERENCES barbearias(id_barbearia) ON DELETE CASCADE
);

CREATE TABLE regras_desconto (
    id_regra INT AUTO_INCREMENT PRIMARY KEY,
    id_barbearia INT NOT NULL,
    dia_semana INT NOT NULL COMMENT '1=Domingo, 2=Segunda, 3=Terça, 4=Quarta, 5=Quinta, 6=Sexta, 7=Sábado',
    hora_inicio TIME NOT NULL,
    hora_fim TIME NOT NULL,
    porcentagem DECIMAL(5,2) NOT NULL COMMENT 'Ex: 20 para 20%',

    FOREIGN KEY (id_barbearia) REFERENCES barbearias(id_barbearia) ON DELETE CASCADE
);

CREATE TABLE agendamentos (
    id_agendamento INT AUTO_INCREMENT PRIMARY KEY,
    id_barbearia INT NOT NULL,
    id_cliente INT NOT NULL,
    id_barbeiro INT NOT NULL,
    id_servico INT NOT NULL,
    data_hora_marcada DATETIME NOT NULL,
    preco_base DECIMAL(10,2) NOT NULL,
    desconto DECIMAL(5,2) NOT NULL DEFAULT 0,
    valor_final DECIMAL(10,2) NOT NULL,
    status ENUM('agendado', 'concluido', 'cancelado') NOT NULL DEFAULT 'agendado',
    horario_ocupado DATETIME AS (IF(status = 'cancelado', NULL, data_hora_marcada)) STORED,
    UNIQUE (id_barbeiro, horario_ocupado),

    FOREIGN KEY (id_barbearia) REFERENCES barbearias(id_barbearia),
    FOREIGN KEY (id_cliente) REFERENCES usuarios(id_usuario),
    FOREIGN KEY (id_barbeiro, id_barbearia) REFERENCES usuarios(id_usuario, id_barbearia),
    FOREIGN KEY (id_servico, id_barbearia) REFERENCES servicos(id_servico, id_barbearia)
);

-- BARBEARIAS

INSERT INTO barbearias (id_barbearia, nome_fantasia, cnpj) VALUES
(1, 'Barbearia do Senai', '12345678000199'),
(2, 'Navalha de Ouro',    '11222333000181'),
(3, 'Old School Barber',  '45723174000110');

-- USUÁRIOS (a senha real é aplicada no UPDATE do final do script)
-- Admin: 1 | Donos: 2, 7, 12 | Barbeiros: 3, 5, 8, 9, 13, 14 | Clientes: 4, 6, 10, 11, 15, 16

INSERT INTO usuarios (id_usuario, id_barbearia, nome, email, cpf, senha, perfil) VALUES
(1, NULL, 'Admin Plataforma', 'admin@smartbarber.com', '52998224725', 'x', 'admin'),
(2, 1, 'Carlos Dono', 'dono@senai.com', '11144477735', 'x', 'dono'),
(3, 1, 'João Barbeiro', 'joao@senai.com', '12345678909', 'x', 'barbeiro'),
(4, NULL, 'Neymar Cliente', 'neymar@senai.com', '86288366757', 'x', 'cliente'),
(5, 1, 'Rafael Souza', 'rafael@senai.com', '28451963773', 'x', 'barbeiro'),
(6, NULL, 'Mariana Costa', 'mariana@senai.com', '70318629496', 'x', 'cliente'),
(7, 2, 'Fernanda Lima', 'dono@navalha.com', '91502734850', 'x', 'dono'),
(8, 2, 'Lucas Prado', 'lucas@navalha.com', '46281039505', 'x', 'barbeiro'),
(9, 2, 'Diego Alves', 'diego@navalha.com', '13792504804', 'x', 'barbeiro'),
(10, NULL, 'Pedro Henrique', 'pedro@email.com', '65834192700', 'x', 'cliente'),
(11, NULL, 'Ana Beatriz', 'ana@email.com', '80457216344', 'x', 'cliente'),
(12, 3, 'Roberto Alves', 'dono@oldschool.com', '39176825086', 'x', 'dono'),
(13, 3, 'Thiago Mendes', 'thiago@oldschool.com', '52740368135', 'x', 'barbeiro'),
(14, 3, 'Felipe Rocha', 'felipe@oldschool.com', '24691370552', 'x', 'barbeiro'),
(15, NULL, 'Juliana Martins', 'juliana@email.com', '81936042703', 'x', 'cliente'),
(16, NULL, 'Carlos Eduardo', 'carlos@email.com', '17052839423', 'x', 'cliente');

-- SERVIÇOS

INSERT INTO servicos (id_servico, id_barbearia, descricao, preco_base, duracao_min) VALUES
(1, 1, 'Corte de cabelo', 40.00, 30),
(2, 1, 'Barba', 30.00, 30),
(3, 1, 'Combo cabelo + barba', 65.00, 60),
(4, 1, 'Sobrancelha', 15.00, 15),
(5, 1, 'Corte infantil', 30.00, 30),
(6, 2, 'Corte de cabelo', 45.00, 30),
(7, 2, 'Barba', 35.00, 30),
(8, 2, 'Combo cabelo + barba', 75.00, 60),
(9, 2, 'Sobrancelha', 20.00, 15),
(10, 2, 'Hidratação capilar', 60.00, 45),
(11, 3, 'Corte de cabelo', 50.00, 30),
(12, 3, 'Barba com toalha quente', 40.00, 30),
(13, 3, 'Combo cabelo + barba', 85.00, 60),
(14, 3, 'Pigmentação de barba', 55.00, 45),
(15, 3, 'Corte infantil', 35.00, 30);

-- REGRAS DE DESCONTO
-- 1) Todos os dias da semana têm uma janela de desconto em cada barbearia
--    (assim qualquer data futura mostra horários com desconto).
-- 2) Depois, algumas promoções extras em dias específicos.
-- dia_semana: 1=Domingo, 2=Segunda, 3=Terça, 4=Quarta, 5=Quinta, 6=Sexta, 7=Sábado

INSERT INTO regras_desconto (id_barbearia, dia_semana, hora_inicio, hora_fim, porcentagem)
SELECT b.id_barbearia, d.dia, b.inicio, b.fim, b.pct
FROM (SELECT 1 AS id_barbearia, '14:00:00' AS inicio, '16:00:00' AS fim, 20 AS pct
      UNION ALL SELECT 2, '09:00:00', '11:00:00', 15
      UNION ALL SELECT 3, '13:00:00', '15:00:00', 10) b
CROSS JOIN (SELECT 1 AS dia UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
            UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7) d;

INSERT INTO regras_desconto (id_barbearia, dia_semana, hora_inicio, hora_fim, porcentagem) VALUES
(1, 4, '09:00:00', '11:00:00', 15),   -- Senai: quarta de manhã
(2, 6, '15:00:00', '17:00:00', 25),   -- Navalha de Ouro: sexta à tarde
(3, 2, '16:00:00', '18:00:00', 30);   -- Old School: segunda no fim do dia

-- AGENDAMENTOS
-- As datas são relativas a HOJE (dia = -10 significa "10 dias atrás", 3 = "daqui a 3 dias"),
-- então a demonstração nunca fica velha. O preço, o desconto e o valor final são calculados
-- aqui pelas mesmas regras que o sistema usa.

INSERT INTO agendamentos
    (id_barbearia, id_cliente, id_barbeiro, id_servico, data_hora_marcada, preco_base, desconto, valor_final, status)
SELECT z.id_barbearia, z.id_cliente, z.id_barbeiro, z.id_servico, z.dh, z.preco_base, z.pct,
       ROUND(z.preco_base * (1 - z.pct / 100), 2), z.status
FROM (
    SELECT u.id_barbearia, u.id_cliente, u.id_barbeiro, u.id_servico, u.dh, u.status, s.preco_base,
           COALESCE((SELECT MAX(r.porcentagem) FROM regras_desconto r
                      WHERE r.id_barbearia = u.id_barbearia
                        AND r.dia_semana = DAYOFWEEK(u.dh)
                        AND TIME(u.dh) >= r.hora_inicio
                        AND TIME(u.dh) <  r.hora_fim), 0) AS pct
    FROM (
        SELECT t.id_barbearia, t.id_cliente, t.id_barbeiro, t.id_servico, t.status,
               TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL t.dia DAY), t.hora) AS dh
        FROM (
            SELECT 1 AS id_barbearia, 4 AS id_cliente, 3 AS id_barbeiro, 1 AS id_servico, -33 AS dia, '09:00:00' AS hora, 'concluido' AS status
            UNION ALL SELECT 1, 6, 3, 3, -33, '10:00:00', 'concluido'
            UNION ALL SELECT 1, 4, 3, 2, -26, '14:00:00', 'concluido'
            UNION ALL SELECT 1, 6, 3, 1, -20, '15:30:00', 'concluido'
            UNION ALL SELECT 1, 4, 3, 3, -14, '09:30:00', 'concluido'
            UNION ALL SELECT 1, 6, 3, 4, -14, '11:00:00', 'concluido'
            UNION ALL SELECT 1, 4, 3, 1, -8, '16:00:00', 'concluido'
            UNION ALL SELECT 1, 6, 3, 2, -3, '10:00:00', 'concluido'
            UNION ALL SELECT 1, 4, 3, 1, -1, '14:30:00', 'concluido'
            UNION ALL SELECT 1, 6, 3, 1, 2, '10:00:00', 'cancelado'
            UNION ALL SELECT 1, 4, 3, 1, 2, '10:00:00', 'agendado'
            UNION ALL SELECT 1, 6, 3, 3, 2, '14:00:00', 'agendado'
            UNION ALL SELECT 1, 4, 3, 2, 5, '09:30:00', 'agendado'
            UNION ALL SELECT 1, 6, 3, 1, 5, '15:00:00', 'agendado'
            UNION ALL SELECT 1, 4, 3, 5, 8, '11:00:00', 'agendado'
            UNION ALL SELECT 1, 6, 5, 1, -31, '09:00:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 3, -25, '10:30:00', 'concluido'
            UNION ALL SELECT 1, 6, 5, 2, -19, '14:00:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 1, -13, '16:30:00', 'concluido'
            UNION ALL SELECT 1, 6, 5, 3, -6, '09:00:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 4, -6, '10:30:00', 'concluido'
            UNION ALL SELECT 1, 6, 5, 1, -2, '15:00:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 1, 1, '09:00:00', 'agendado'
            UNION ALL SELECT 1, 6, 5, 3, 3, '14:00:00', 'agendado'
            UNION ALL SELECT 1, 4, 5, 2, 6, '10:00:00', 'agendado'
            UNION ALL SELECT 1, 6, 5, 5, 9, '16:00:00', 'agendado'
            UNION ALL SELECT 2, 10, 8, 6, -32, '09:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 8, 8, -27, '10:00:00', 'concluido'
            UNION ALL SELECT 2, 10, 8, 7, -21, '14:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 8, 6, -15, '09:30:00', 'concluido'
            UNION ALL SELECT 2, 10, 8, 10, -9, '15:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 8, 9, -9, '16:00:00', 'concluido'
            UNION ALL SELECT 2, 10, 8, 6, -4, '10:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 8, 6, 1, '09:00:00', 'agendado'
            UNION ALL SELECT 2, 10, 8, 8, 3, '10:00:00', 'agendado'
            UNION ALL SELECT 2, 11, 8, 7, 4, '14:30:00', 'agendado'
            UNION ALL SELECT 2, 10, 8, 6, 7, '11:00:00', 'cancelado'
            UNION ALL SELECT 2, 11, 8, 6, 7, '11:00:00', 'agendado'
            UNION ALL SELECT 2, 11, 9, 6, -30, '11:00:00', 'concluido'
            UNION ALL SELECT 2, 10, 9, 8, -23, '09:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 9, 7, -17, '15:30:00', 'concluido'
            UNION ALL SELECT 2, 10, 9, 6, -11, '10:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 9, 10, -5, '14:00:00', 'concluido'
            UNION ALL SELECT 2, 10, 9, 9, -5, '15:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 9, 6, -1, '09:30:00', 'concluido'
            UNION ALL SELECT 2, 10, 9, 6, 2, '09:30:00', 'agendado'
            UNION ALL SELECT 2, 11, 9, 8, 5, '14:00:00', 'agendado'
            UNION ALL SELECT 2, 10, 9, 7, 8, '10:30:00', 'agendado'
            UNION ALL SELECT 3, 15, 13, 11, -34, '09:00:00', 'concluido'
            UNION ALL SELECT 3, 16, 13, 13, -28, '13:00:00', 'concluido'
            UNION ALL SELECT 3, 15, 13, 12, -22, '14:30:00', 'concluido'
            UNION ALL SELECT 3, 16, 13, 14, -16, '10:00:00', 'concluido'
            UNION ALL SELECT 3, 15, 13, 11, -10, '16:00:00', 'concluido'
            UNION ALL SELECT 3, 16, 13, 12, -4, '09:30:00', 'concluido'
            UNION ALL SELECT 3, 16, 13, 11, 1, '13:00:00', 'agendado'
            UNION ALL SELECT 3, 15, 13, 13, 3, '09:00:00', 'agendado'
            UNION ALL SELECT 3, 16, 13, 12, 6, '14:00:00', 'agendado'
            UNION ALL SELECT 3, 15, 13, 11, 6, '15:00:00', 'cancelado'
            UNION ALL SELECT 3, 16, 14, 11, -29, '10:00:00', 'concluido'
            UNION ALL SELECT 3, 15, 14, 13, -24, '14:00:00', 'concluido'
            UNION ALL SELECT 3, 16, 14, 12, -18, '09:00:00', 'concluido'
            UNION ALL SELECT 3, 15, 14, 14, -12, '15:00:00', 'concluido'
            UNION ALL SELECT 3, 16, 14, 15, -7, '11:00:00', 'concluido'
            UNION ALL SELECT 3, 15, 14, 11, -2, '13:30:00', 'concluido'
            UNION ALL SELECT 3, 15, 14, 11, 2, '14:00:00', 'agendado'
            UNION ALL SELECT 3, 16, 14, 13, 4, '10:00:00', 'agendado'
            UNION ALL SELECT 3, 15, 14, 12, 7, '16:00:00', 'agendado'
            UNION ALL SELECT 3, 16, 14, 14, 9, '09:30:00', 'agendado'
        ) t
    ) u
    JOIN servicos s ON s.id_servico = u.id_servico
) z;

-- AGENDAMENTOS EXTRAS (agenda mais cheia)
-- Datas FIXAS de 01/11/2026 a 16/12/2026. Ate 03/12 = concluidos (alimentam o relatorio);
-- a partir de 04/12 = agendados. Preco e desconto calculados pelas mesmas regras do sistema.
-- INSERT IGNORE: se algum horario coincidir com o seed acima, o banco pula essa linha.

INSERT IGNORE INTO agendamentos
    (id_barbearia, id_cliente, id_barbeiro, id_servico, data_hora_marcada, preco_base, desconto, valor_final, status)
SELECT z.id_barbearia, z.id_cliente, z.id_barbeiro, z.id_servico, z.dh, z.preco_base, z.pct,
       ROUND(z.preco_base * (1 - z.pct / 100), 2), z.status
FROM (
    SELECT u.id_barbearia, u.id_cliente, u.id_barbeiro, u.id_servico, u.dh, u.status, s.preco_base,
           COALESCE((SELECT MAX(r.porcentagem) FROM regras_desconto r
                      WHERE r.id_barbearia = u.id_barbearia
                        AND r.dia_semana = DAYOFWEEK(u.dh)
                        AND TIME(u.dh) >= r.hora_inicio
                        AND TIME(u.dh) <  r.hora_fim), 0) AS pct
    FROM (
        SELECT t.id_barbearia, t.id_cliente, t.id_barbeiro, t.id_servico, t.status,
               TIMESTAMP(t.dia, t.hora) AS dh
        FROM (
            SELECT 2 AS id_barbearia, 16 AS id_cliente, 8 AS id_barbeiro, 6 AS id_servico, '2026-11-02' AS dia, '09:00:00' AS hora, 'concluido' AS status
            UNION ALL SELECT 2, 4, 8, 6, '2026-11-02', '10:00:00', 'concluido'
            UNION ALL SELECT 3, 15, 13, 13, '2026-11-02', '10:00:00', 'concluido'
            UNION ALL SELECT 2, 10, 9, 6, '2026-11-02', '13:00:00', 'cancelado'
            UNION ALL SELECT 3, 4, 14, 12, '2026-11-02', '13:30:00', 'concluido'
            UNION ALL SELECT 2, 16, 9, 10, '2026-11-02', '15:00:00', 'concluido'
            UNION ALL SELECT 3, 11, 14, 11, '2026-11-02', '16:00:00', 'concluido'
            UNION ALL SELECT 2, 15, 8, 9, '2026-11-02', '16:30:00', 'concluido'
            UNION ALL SELECT 1, 16, 3, 1, '2026-11-02', '17:00:00', 'concluido'
            UNION ALL SELECT 1, 11, 5, 5, '2026-11-02', '17:30:00', 'concluido'
            UNION ALL SELECT 1, 15, 5, 2, '2026-11-03', '09:00:00', 'concluido'
            UNION ALL SELECT 3, 4, 14, 12, '2026-11-03', '09:00:00', 'concluido'
            UNION ALL SELECT 1, 16, 5, 1, '2026-11-03', '09:30:00', 'concluido'
            UNION ALL SELECT 2, 6, 9, 6, '2026-11-03', '09:30:00', 'concluido'
            UNION ALL SELECT 3, 10, 13, 12, '2026-11-03', '09:30:00', 'concluido'
            UNION ALL SELECT 1, 11, 3, 2, '2026-11-03', '10:30:00', 'concluido'
            UNION ALL SELECT 2, 16, 8, 10, '2026-11-03', '10:30:00', 'concluido'
            UNION ALL SELECT 3, 11, 13, 11, '2026-11-03', '11:30:00', 'concluido'
            UNION ALL SELECT 3, 11, 14, 15, '2026-11-03', '13:00:00', 'concluido'
            UNION ALL SELECT 2, 16, 8, 6, '2026-11-03', '15:00:00', 'cancelado'
            UNION ALL SELECT 1, 15, 3, 1, '2026-11-03', '15:30:00', 'cancelado'
            UNION ALL SELECT 2, 11, 8, 6, '2026-11-03', '15:30:00', 'concluido'
            UNION ALL SELECT 2, 6, 9, 10, '2026-11-03', '15:30:00', 'concluido'
            UNION ALL SELECT 1, 11, 3, 4, '2026-11-03', '16:30:00', 'cancelado'
            UNION ALL SELECT 2, 16, 9, 9, '2026-11-03', '17:00:00', 'concluido'
            UNION ALL SELECT 3, 11, 13, 15, '2026-11-03', '17:00:00', 'concluido'
            UNION ALL SELECT 2, 4, 9, 6, '2026-11-04', '09:00:00', 'concluido'
            UNION ALL SELECT 1, 15, 3, 1, '2026-11-04', '09:30:00', 'cancelado'
            UNION ALL SELECT 3, 6, 14, 12, '2026-11-04', '09:30:00', 'concluido'
            UNION ALL SELECT 1, 15, 3, 2, '2026-11-04', '10:00:00', 'concluido'
            UNION ALL SELECT 2, 4, 8, 6, '2026-11-04', '10:00:00', 'concluido'
            UNION ALL SELECT 2, 15, 8, 6, '2026-11-04', '11:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 8, 7, '2026-11-04', '12:00:00', 'concluido'
            UNION ALL SELECT 1, 11, 5, 1, '2026-11-04', '12:30:00', 'concluido'
            UNION ALL SELECT 3, 16, 14, 12, '2026-11-04', '12:30:00', 'concluido'
            UNION ALL SELECT 2, 11, 9, 6, '2026-11-04', '13:30:00', 'concluido'
            UNION ALL SELECT 1, 6, 3, 3, '2026-11-04', '14:30:00', 'concluido'
            UNION ALL SELECT 2, 15, 9, 6, '2026-11-04', '16:00:00', 'concluido'
            UNION ALL SELECT 1, 16, 5, 2, '2026-11-04', '16:30:00', 'concluido'
            UNION ALL SELECT 1, 10, 5, 5, '2026-11-04', '17:00:00', 'concluido'
            UNION ALL SELECT 3, 6, 13, 11, '2026-11-04', '17:00:00', 'concluido'
            UNION ALL SELECT 1, 6, 5, 1, '2026-11-05', '09:00:00', 'concluido'
            UNION ALL SELECT 3, 11, 13, 11, '2026-11-05', '10:00:00', 'concluido'
            UNION ALL SELECT 2, 10, 8, 6, '2026-11-05', '11:30:00', 'concluido'
            UNION ALL SELECT 3, 4, 14, 12, '2026-11-05', '11:30:00', 'concluido'
            UNION ALL SELECT 2, 4, 9, 7, '2026-11-05', '13:00:00', 'concluido'
            UNION ALL SELECT 1, 10, 5, 4, '2026-11-05', '15:00:00', 'concluido'
            UNION ALL SELECT 2, 10, 8, 10, '2026-11-05', '15:30:00', 'concluido'
            UNION ALL SELECT 2, 4, 9, 7, '2026-11-05', '16:00:00', 'concluido'
            UNION ALL SELECT 1, 6, 5, 1, '2026-11-05', '17:00:00', 'concluido'
            UNION ALL SELECT 1, 4, 3, 1, '2026-11-05', '17:30:00', 'concluido'
            UNION ALL SELECT 3, 16, 14, 11, '2026-11-05', '17:30:00', 'concluido'
            UNION ALL SELECT 2, 11, 8, 6, '2026-11-06', '09:00:00', 'concluido'
            UNION ALL SELECT 3, 10, 14, 12, '2026-11-06', '09:00:00', 'concluido'
            UNION ALL SELECT 1, 10, 5, 1, '2026-11-06', '09:30:00', 'concluido'
            UNION ALL SELECT 3, 11, 13, 13, '2026-11-06', '09:30:00', 'concluido'
            UNION ALL SELECT 1, 10, 3, 2, '2026-11-06', '10:30:00', 'concluido'
            UNION ALL SELECT 1, 15, 5, 1, '2026-11-06', '10:30:00', 'concluido'
            UNION ALL SELECT 2, 4, 8, 6, '2026-11-06', '12:30:00', 'concluido'
            UNION ALL SELECT 1, 15, 3, 1, '2026-11-06', '13:00:00', 'concluido'
            UNION ALL SELECT 1, 15, 3, 3, '2026-11-06', '13:30:00', 'concluido'
            UNION ALL SELECT 2, 10, 8, 9, '2026-11-06', '13:30:00', 'concluido'
            UNION ALL SELECT 2, 10, 9, 8, '2026-11-06', '14:30:00', 'concluido'
            UNION ALL SELECT 3, 15, 13, 15, '2026-11-06', '14:30:00', 'concluido'
            UNION ALL SELECT 3, 4, 14, 11, '2026-11-06', '14:30:00', 'concluido'
            UNION ALL SELECT 3, 11, 13, 11, '2026-11-06', '16:00:00', 'cancelado'
            UNION ALL SELECT 1, 15, 3, 1, '2026-11-07', '09:00:00', 'cancelado'
            UNION ALL SELECT 2, 10, 9, 6, '2026-11-07', '09:00:00', 'concluido'
            UNION ALL SELECT 3, 16, 14, 11, '2026-11-07', '09:00:00', 'cancelado'
            UNION ALL SELECT 1, 16, 3, 1, '2026-11-07', '09:30:00', 'cancelado'
            UNION ALL SELECT 1, 10, 3, 3, '2026-11-07', '10:30:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 3, '2026-11-07', '10:30:00', 'concluido'
            UNION ALL SELECT 3, 15, 13, 12, '2026-11-07', '11:30:00', 'concluido'
            UNION ALL SELECT 2, 6, 8, 7, '2026-11-07', '12:30:00', 'concluido'
            UNION ALL SELECT 3, 16, 14, 12, '2026-11-07', '12:30:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 1, '2026-11-07', '13:30:00', 'concluido'
            UNION ALL SELECT 3, 6, 13, 11, '2026-11-07', '14:00:00', 'cancelado'
            UNION ALL SELECT 2, 11, 8, 6, '2026-11-07', '15:00:00', 'concluido'
            UNION ALL SELECT 2, 10, 9, 8, '2026-11-07', '15:00:00', 'concluido'
            UNION ALL SELECT 3, 16, 14, 11, '2026-11-07', '15:00:00', 'cancelado'
            UNION ALL SELECT 3, 10, 13, 15, '2026-11-07', '17:00:00', 'concluido'
            UNION ALL SELECT 2, 10, 8, 6, '2026-11-09', '09:00:00', 'concluido'
            UNION ALL SELECT 3, 15, 13, 13, '2026-11-09', '09:00:00', 'concluido'
            UNION ALL SELECT 3, 16, 14, 11, '2026-11-09', '09:30:00', 'concluido'
            UNION ALL SELECT 3, 10, 14, 14, '2026-11-09', '11:30:00', 'concluido'
            UNION ALL SELECT 1, 10, 3, 2, '2026-11-09', '13:00:00', 'concluido'
            UNION ALL SELECT 1, 6, 5, 5, '2026-11-09', '13:30:00', 'concluido'
            UNION ALL SELECT 3, 15, 13, 14, '2026-11-09', '13:30:00', 'concluido'
            UNION ALL SELECT 2, 4, 8, 9, '2026-11-09', '15:30:00', 'concluido'
            UNION ALL SELECT 1, 15, 5, 1, '2026-11-09', '16:00:00', 'concluido'
            UNION ALL SELECT 3, 4, 14, 11, '2026-11-09', '17:00:00', 'concluido'
            UNION ALL SELECT 2, 16, 9, 6, '2026-11-09', '17:30:00', 'concluido'
            UNION ALL SELECT 3, 15, 13, 11, '2026-11-09', '17:30:00', 'concluido'
            UNION ALL SELECT 1, 10, 5, 2, '2026-11-10', '09:00:00', 'concluido'
            UNION ALL SELECT 3, 11, 13, 14, '2026-11-10', '10:00:00', 'concluido'
            UNION ALL SELECT 2, 15, 8, 6, '2026-11-10', '11:00:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 2, '2026-11-10', '11:30:00', 'cancelado'
            UNION ALL SELECT 3, 6, 14, 14, '2026-11-10', '12:30:00', 'concluido'
            UNION ALL SELECT 2, 15, 9, 6, '2026-11-10', '13:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 8, 6, '2026-11-10', '14:00:00', 'concluido'
            UNION ALL SELECT 3, 10, 14, 12, '2026-11-10', '14:00:00', 'cancelado'
            UNION ALL SELECT 1, 6, 3, 1, '2026-11-10', '15:00:00', 'cancelado'
            UNION ALL SELECT 2, 15, 9, 8, '2026-11-10', '16:00:00', 'concluido'
            UNION ALL SELECT 1, 11, 3, 3, '2026-11-10', '16:30:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 1, '2026-11-10', '17:00:00', 'concluido'
            UNION ALL SELECT 2, 6, 9, 6, '2026-11-10', '17:00:00', 'concluido'
            UNION ALL SELECT 2, 15, 8, 7, '2026-11-11', '09:00:00', 'concluido'
            UNION ALL SELECT 3, 6, 13, 11, '2026-11-11', '09:30:00', 'concluido'
            UNION ALL SELECT 2, 16, 9, 7, '2026-11-11', '10:30:00', 'concluido'
            UNION ALL SELECT 1, 11, 5, 1, '2026-11-11', '11:00:00', 'concluido'
            UNION ALL SELECT 2, 4, 9, 10, '2026-11-11', '11:30:00', 'concluido'
            UNION ALL SELECT 3, 10, 13, 13, '2026-11-11', '13:00:00', 'concluido'
            UNION ALL SELECT 2, 15, 8, 6, '2026-11-11', '13:30:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 2, '2026-11-11', '14:00:00', 'concluido'
            UNION ALL SELECT 2, 6, 8, 6, '2026-11-11', '14:00:00', 'concluido'
            UNION ALL SELECT 3, 15, 13, 11, '2026-11-11', '14:00:00', 'concluido'
            UNION ALL SELECT 1, 11, 3, 5, '2026-11-11', '14:30:00', 'concluido'
            UNION ALL SELECT 1, 6, 3, 1, '2026-11-11', '16:00:00', 'concluido'
            UNION ALL SELECT 1, 10, 5, 4, '2026-11-11', '16:00:00', 'concluido'
            UNION ALL SELECT 1, 11, 3, 3, '2026-11-11', '16:30:00', 'concluido'
            UNION ALL SELECT 3, 10, 14, 14, '2026-11-11', '17:00:00', 'concluido'
            UNION ALL SELECT 2, 15, 9, 7, '2026-11-11', '17:30:00', 'concluido'
            UNION ALL SELECT 3, 15, 14, 11, '2026-11-12', '10:00:00', 'concluido'
            UNION ALL SELECT 1, 10, 3, 5, '2026-11-12', '11:00:00', 'cancelado'
            UNION ALL SELECT 1, 16, 5, 1, '2026-11-12', '11:30:00', 'concluido'
            UNION ALL SELECT 1, 15, 3, 1, '2026-11-12', '12:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 8, 6, '2026-11-12', '13:00:00', 'concluido'
            UNION ALL SELECT 2, 4, 9, 10, '2026-11-12', '13:00:00', 'concluido'
            UNION ALL SELECT 3, 15, 13, 11, '2026-11-12', '13:00:00', 'concluido'
            UNION ALL SELECT 3, 11, 14, 14, '2026-11-12', '13:30:00', 'concluido'
            UNION ALL SELECT 2, 10, 9, 8, '2026-11-12', '14:00:00', 'concluido'
            UNION ALL SELECT 3, 4, 13, 11, '2026-11-12', '15:30:00', 'concluido'
            UNION ALL SELECT 2, 10, 9, 6, '2026-11-12', '16:30:00', 'concluido'
            UNION ALL SELECT 1, 16, 5, 2, '2026-11-12', '17:00:00', 'concluido'
            UNION ALL SELECT 3, 15, 14, 15, '2026-11-12', '17:00:00', 'concluido'
            UNION ALL SELECT 2, 10, 9, 7, '2026-11-13', '09:30:00', 'concluido'
            UNION ALL SELECT 3, 11, 14, 15, '2026-11-13', '10:00:00', 'concluido'
            UNION ALL SELECT 2, 16, 8, 7, '2026-11-13', '11:00:00', 'concluido'
            UNION ALL SELECT 2, 6, 9, 10, '2026-11-13', '11:30:00', 'concluido'
            UNION ALL SELECT 3, 16, 13, 13, '2026-11-13', '11:30:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 1, '2026-11-13', '12:00:00', 'concluido'
            UNION ALL SELECT 1, 16, 5, 4, '2026-11-13', '13:00:00', 'concluido'
            UNION ALL SELECT 3, 6, 14, 15, '2026-11-13', '13:30:00', 'concluido'
            UNION ALL SELECT 1, 10, 5, 2, '2026-11-13', '14:00:00', 'cancelado'
            UNION ALL SELECT 3, 6, 14, 12, '2026-11-13', '14:00:00', 'concluido'
            UNION ALL SELECT 2, 6, 9, 7, '2026-11-13', '14:30:00', 'concluido'
            UNION ALL SELECT 1, 15, 3, 4, '2026-11-13', '17:00:00', 'concluido'
            UNION ALL SELECT 2, 6, 8, 7, '2026-11-13', '17:30:00', 'concluido'
            UNION ALL SELECT 1, 4, 3, 2, '2026-11-14', '09:30:00', 'concluido'
            UNION ALL SELECT 1, 11, 5, 2, '2026-11-14', '10:00:00', 'concluido'
            UNION ALL SELECT 2, 6, 9, 8, '2026-11-14', '10:30:00', 'concluido'
            UNION ALL SELECT 3, 10, 14, 14, '2026-11-14', '10:30:00', 'concluido'
            UNION ALL SELECT 1, 6, 5, 1, '2026-11-14', '11:30:00', 'concluido'
            UNION ALL SELECT 2, 15, 8, 6, '2026-11-14', '11:30:00', 'cancelado'
            UNION ALL SELECT 2, 16, 9, 6, '2026-11-14', '12:00:00', 'concluido'
            UNION ALL SELECT 1, 10, 3, 4, '2026-11-14', '13:00:00', 'concluido'
            UNION ALL SELECT 2, 16, 8, 8, '2026-11-14', '13:30:00', 'concluido'
            UNION ALL SELECT 2, 16, 9, 9, '2026-11-14', '14:30:00', 'concluido'
            UNION ALL SELECT 3, 11, 13, 12, '2026-11-14', '14:30:00', 'concluido'
            UNION ALL SELECT 2, 11, 8, 7, '2026-11-14', '15:30:00', 'concluido'
            UNION ALL SELECT 3, 4, 13, 11, '2026-11-14', '15:30:00', 'concluido'
            UNION ALL SELECT 3, 11, 13, 11, '2026-11-14', '17:00:00', 'cancelado'
            UNION ALL SELECT 3, 10, 14, 15, '2026-11-14', '17:30:00', 'concluido'
            UNION ALL SELECT 1, 15, 3, 2, '2026-11-16', '10:00:00', 'cancelado'
            UNION ALL SELECT 3, 10, 14, 12, '2026-11-16', '11:00:00', 'concluido'
            UNION ALL SELECT 1, 15, 5, 1, '2026-11-16', '11:30:00', 'concluido'
            UNION ALL SELECT 3, 11, 14, 12, '2026-11-16', '12:00:00', 'concluido'
            UNION ALL SELECT 1, 6, 5, 1, '2026-11-16', '14:00:00', 'concluido'
            UNION ALL SELECT 2, 16, 8, 7, '2026-11-16', '14:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 9, 6, '2026-11-16', '14:00:00', 'concluido'
            UNION ALL SELECT 3, 11, 14, 12, '2026-11-16', '15:00:00', 'concluido'
            UNION ALL SELECT 1, 15, 5, 1, '2026-11-16', '16:00:00', 'concluido'
            UNION ALL SELECT 2, 16, 9, 6, '2026-11-16', '16:00:00', 'concluido'
            UNION ALL SELECT 3, 6, 13, 12, '2026-11-16', '16:00:00', 'concluido'
            UNION ALL SELECT 1, 10, 5, 1, '2026-11-17', '09:30:00', 'concluido'
            UNION ALL SELECT 3, 6, 13, 15, '2026-11-17', '09:30:00', 'concluido'
            UNION ALL SELECT 3, 11, 14, 11, '2026-11-17', '09:30:00', 'cancelado'
            UNION ALL SELECT 3, 16, 13, 11, '2026-11-17', '11:30:00', 'concluido'
            UNION ALL SELECT 1, 6, 3, 1, '2026-11-17', '14:30:00', 'concluido'
            UNION ALL SELECT 2, 4, 8, 7, '2026-11-17', '14:30:00', 'concluido'
            UNION ALL SELECT 3, 16, 13, 13, '2026-11-17', '14:30:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 1, '2026-11-17', '15:00:00', 'concluido'
            UNION ALL SELECT 1, 16, 3, 1, '2026-11-17', '15:30:00', 'concluido'
            UNION ALL SELECT 1, 11, 5, 4, '2026-11-17', '15:30:00', 'cancelado'
            UNION ALL SELECT 1, 6, 3, 1, '2026-11-17', '17:00:00', 'cancelado'
            UNION ALL SELECT 2, 4, 9, 6, '2026-11-17', '17:30:00', 'cancelado'
            UNION ALL SELECT 2, 10, 8, 7, '2026-11-18', '09:00:00', 'concluido'
            UNION ALL SELECT 3, 16, 14, 11, '2026-11-18', '09:00:00', 'concluido'
            UNION ALL SELECT 3, 16, 13, 14, '2026-11-18', '10:00:00', 'concluido'
            UNION ALL SELECT 2, 6, 8, 8, '2026-11-18', '11:30:00', 'concluido'
            UNION ALL SELECT 1, 11, 5, 2, '2026-11-18', '12:30:00', 'concluido'
            UNION ALL SELECT 2, 11, 8, 6, '2026-11-18', '14:00:00', 'concluido'
            UNION ALL SELECT 3, 15, 14, 13, '2026-11-18', '14:00:00', 'cancelado'
            UNION ALL SELECT 1, 15, 5, 1, '2026-11-18', '15:00:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 2, '2026-11-18', '16:00:00', 'concluido'
            UNION ALL SELECT 2, 16, 9, 9, '2026-11-18', '16:30:00', 'concluido'
            UNION ALL SELECT 1, 6, 3, 5, '2026-11-18', '17:30:00', 'concluido'
            UNION ALL SELECT 3, 4, 13, 11, '2026-11-18', '17:30:00', 'concluido'
            UNION ALL SELECT 1, 10, 5, 1, '2026-11-19', '09:00:00', 'cancelado'
            UNION ALL SELECT 2, 11, 9, 6, '2026-11-19', '10:00:00', 'cancelado'
            UNION ALL SELECT 2, 4, 9, 6, '2026-11-19', '10:30:00', 'concluido'
            UNION ALL SELECT 2, 11, 9, 6, '2026-11-19', '11:00:00', 'concluido'
            UNION ALL SELECT 1, 10, 5, 3, '2026-11-19', '11:30:00', 'concluido'
            UNION ALL SELECT 2, 15, 8, 7, '2026-11-19', '11:30:00', 'cancelado'
            UNION ALL SELECT 1, 10, 3, 1, '2026-11-19', '12:30:00', 'concluido'
            UNION ALL SELECT 3, 10, 13, 14, '2026-11-19', '13:30:00', 'concluido'
            UNION ALL SELECT 2, 10, 8, 6, '2026-11-19', '15:30:00', 'concluido'
            UNION ALL SELECT 1, 15, 5, 1, '2026-11-19', '16:00:00', 'concluido'
            UNION ALL SELECT 2, 4, 8, 10, '2026-11-19', '16:30:00', 'concluido'
            UNION ALL SELECT 3, 10, 13, 13, '2026-11-19', '16:30:00', 'concluido'
            UNION ALL SELECT 3, 4, 14, 11, '2026-11-19', '17:30:00', 'concluido'
            UNION ALL SELECT 3, 11, 14, 12, '2026-11-20', '09:00:00', 'concluido'
            UNION ALL SELECT 2, 16, 8, 7, '2026-11-20', '09:30:00', 'concluido'
            UNION ALL SELECT 3, 15, 13, 11, '2026-11-20', '09:30:00', 'concluido'
            UNION ALL SELECT 1, 4, 3, 3, '2026-11-20', '11:30:00', 'concluido'
            UNION ALL SELECT 1, 15, 5, 3, '2026-11-20', '13:30:00', 'concluido'
            UNION ALL SELECT 1, 16, 3, 1, '2026-11-20', '14:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 8, 8, '2026-11-20', '14:30:00', 'concluido'
            UNION ALL SELECT 1, 6, 3, 1, '2026-11-20', '15:00:00', 'concluido'
            UNION ALL SELECT 2, 16, 9, 6, '2026-11-20', '15:30:00', 'concluido'
            UNION ALL SELECT 3, 6, 14, 11, '2026-11-20', '15:30:00', 'cancelado'
            UNION ALL SELECT 3, 16, 13, 15, '2026-11-20', '16:30:00', 'concluido'
            UNION ALL SELECT 3, 10, 14, 15, '2026-11-20', '17:00:00', 'concluido'
            UNION ALL SELECT 1, 4, 3, 1, '2026-11-21', '09:00:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 1, '2026-11-21', '10:00:00', 'concluido'
            UNION ALL SELECT 3, 10, 13, 12, '2026-11-21', '10:00:00', 'concluido'
            UNION ALL SELECT 1, 11, 5, 2, '2026-11-21', '10:30:00', 'concluido'
            UNION ALL SELECT 2, 4, 8, 10, '2026-11-21', '10:30:00', 'concluido'
            UNION ALL SELECT 2, 11, 9, 6, '2026-11-21', '11:00:00', 'concluido'
            UNION ALL SELECT 3, 15, 14, 11, '2026-11-21', '11:00:00', 'concluido'
            UNION ALL SELECT 1, 11, 3, 2, '2026-11-21', '11:30:00', 'concluido'
            UNION ALL SELECT 2, 15, 8, 8, '2026-11-21', '12:00:00', 'concluido'
            UNION ALL SELECT 1, 6, 3, 3, '2026-11-21', '14:30:00', 'concluido'
            UNION ALL SELECT 3, 4, 14, 13, '2026-11-21', '14:30:00', 'concluido'
            UNION ALL SELECT 2, 6, 9, 9, '2026-11-21', '15:30:00', 'concluido'
            UNION ALL SELECT 3, 4, 13, 12, '2026-11-21', '15:30:00', 'concluido'
            UNION ALL SELECT 1, 15, 5, 1, '2026-11-21', '16:00:00', 'concluido'
            UNION ALL SELECT 2, 16, 8, 8, '2026-11-21', '16:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 9, 7, '2026-11-21', '16:00:00', 'concluido'
            UNION ALL SELECT 3, 10, 13, 11, '2026-11-23', '09:00:00', 'concluido'
            UNION ALL SELECT 3, 16, 14, 12, '2026-11-23', '09:00:00', 'concluido'
            UNION ALL SELECT 2, 10, 9, 6, '2026-11-23', '10:30:00', 'concluido'
            UNION ALL SELECT 1, 15, 3, 3, '2026-11-23', '11:30:00', 'concluido'
            UNION ALL SELECT 2, 4, 8, 6, '2026-11-23', '12:30:00', 'cancelado'
            UNION ALL SELECT 1, 10, 3, 1, '2026-11-23', '13:00:00', 'concluido'
            UNION ALL SELECT 1, 15, 5, 2, '2026-11-23', '13:00:00', 'concluido'
            UNION ALL SELECT 1, 6, 3, 3, '2026-11-23', '13:30:00', 'concluido'
            UNION ALL SELECT 2, 16, 9, 7, '2026-11-23', '14:00:00', 'cancelado'
            UNION ALL SELECT 2, 15, 9, 7, '2026-11-23', '15:30:00', 'concluido'
            UNION ALL SELECT 2, 6, 8, 8, '2026-11-23', '16:00:00', 'concluido'
            UNION ALL SELECT 3, 15, 13, 14, '2026-11-23', '16:00:00', 'concluido'
            UNION ALL SELECT 3, 4, 14, 14, '2026-11-23', '16:30:00', 'concluido'
            UNION ALL SELECT 1, 10, 5, 3, '2026-11-24', '09:30:00', 'concluido'
            UNION ALL SELECT 2, 4, 8, 6, '2026-11-24', '10:00:00', 'concluido'
            UNION ALL SELECT 1, 10, 3, 4, '2026-11-24', '10:30:00', 'concluido'
            UNION ALL SELECT 3, 6, 13, 14, '2026-11-24', '10:30:00', 'concluido'
            UNION ALL SELECT 2, 10, 9, 7, '2026-11-24', '11:00:00', 'concluido'
            UNION ALL SELECT 3, 16, 14, 11, '2026-11-24', '11:30:00', 'concluido'
            UNION ALL SELECT 1, 6, 3, 1, '2026-11-24', '12:30:00', 'concluido'
            UNION ALL SELECT 1, 4, 3, 1, '2026-11-24', '13:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 9, 8, '2026-11-24', '13:30:00', 'cancelado'
            UNION ALL SELECT 2, 4, 8, 6, '2026-11-24', '15:00:00', 'concluido'
            UNION ALL SELECT 3, 16, 13, 11, '2026-11-24', '15:00:00', 'concluido'
            UNION ALL SELECT 3, 11, 13, 12, '2026-11-24', '15:30:00', 'concluido'
            UNION ALL SELECT 2, 6, 9, 7, '2026-11-24', '16:00:00', 'cancelado'
            UNION ALL SELECT 3, 15, 14, 15, '2026-11-24', '16:00:00', 'concluido'
            UNION ALL SELECT 1, 11, 5, 5, '2026-11-24', '17:30:00', 'concluido'
            UNION ALL SELECT 1, 10, 5, 5, '2026-11-25', '09:00:00', 'concluido'
            UNION ALL SELECT 3, 15, 14, 11, '2026-11-25', '12:00:00', 'concluido'
            UNION ALL SELECT 2, 6, 8, 6, '2026-11-25', '12:30:00', 'concluido'
            UNION ALL SELECT 1, 4, 3, 1, '2026-11-25', '15:00:00', 'concluido'
            UNION ALL SELECT 3, 15, 13, 13, '2026-11-25', '16:00:00', 'concluido'
            UNION ALL SELECT 2, 4, 9, 6, '2026-11-25', '17:30:00', 'concluido'
            UNION ALL SELECT 2, 10, 8, 8, '2026-11-26', '09:30:00', 'concluido'
            UNION ALL SELECT 3, 4, 13, 11, '2026-11-26', '09:30:00', 'concluido'
            UNION ALL SELECT 2, 6, 9, 6, '2026-11-26', '10:30:00', 'concluido'
            UNION ALL SELECT 3, 10, 14, 14, '2026-11-26', '10:30:00', 'concluido'
            UNION ALL SELECT 3, 16, 13, 12, '2026-11-26', '12:00:00', 'concluido'
            UNION ALL SELECT 2, 16, 8, 7, '2026-11-26', '12:30:00', 'concluido'
            UNION ALL SELECT 2, 15, 8, 6, '2026-11-26', '13:30:00', 'concluido'
            UNION ALL SELECT 3, 6, 14, 11, '2026-11-26', '14:00:00', 'concluido'
            UNION ALL SELECT 2, 4, 9, 6, '2026-11-26', '15:30:00', 'concluido'
            UNION ALL SELECT 3, 16, 14, 12, '2026-11-26', '15:30:00', 'concluido'
            UNION ALL SELECT 1, 10, 3, 1, '2026-11-26', '16:30:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 5, '2026-11-26', '16:30:00', 'cancelado'
            UNION ALL SELECT 3, 4, 14, 15, '2026-11-27', '09:00:00', 'concluido'
            UNION ALL SELECT 1, 10, 3, 3, '2026-11-27', '09:30:00', 'concluido'
            UNION ALL SELECT 2, 16, 8, 7, '2026-11-27', '09:30:00', 'concluido'
            UNION ALL SELECT 1, 16, 5, 2, '2026-11-27', '10:00:00', 'concluido'
            UNION ALL SELECT 3, 10, 13, 12, '2026-11-27', '12:00:00', 'cancelado'
            UNION ALL SELECT 1, 10, 3, 2, '2026-11-27', '14:00:00', 'concluido'
            UNION ALL SELECT 2, 4, 9, 10, '2026-11-27', '14:30:00', 'concluido'
            UNION ALL SELECT 1, 16, 3, 2, '2026-11-27', '16:30:00', 'concluido'
            UNION ALL SELECT 2, 11, 9, 6, '2026-11-27', '16:30:00', 'concluido'
            UNION ALL SELECT 3, 10, 14, 15, '2026-11-27', '16:30:00', 'concluido'
            UNION ALL SELECT 1, 10, 5, 2, '2026-11-27', '17:00:00', 'concluido'
            UNION ALL SELECT 3, 10, 13, 13, '2026-11-28', '09:30:00', 'concluido'
            UNION ALL SELECT 3, 15, 14, 11, '2026-11-28', '09:30:00', 'concluido'
            UNION ALL SELECT 3, 16, 14, 12, '2026-11-28', '10:30:00', 'concluido'
            UNION ALL SELECT 2, 10, 9, 6, '2026-11-28', '12:30:00', 'concluido'
            UNION ALL SELECT 2, 6, 8, 6, '2026-11-28', '13:00:00', 'concluido'
            UNION ALL SELECT 3, 4, 14, 13, '2026-11-28', '13:00:00', 'concluido'
            UNION ALL SELECT 1, 6, 3, 4, '2026-11-28', '13:30:00', 'concluido'
            UNION ALL SELECT 2, 15, 8, 8, '2026-11-28', '14:00:00', 'concluido'
            UNION ALL SELECT 3, 16, 13, 14, '2026-11-28', '14:00:00', 'concluido'
            UNION ALL SELECT 1, 10, 5, 1, '2026-11-28', '15:00:00', 'concluido'
            UNION ALL SELECT 1, 11, 3, 2, '2026-11-28', '15:30:00', 'concluido'
            UNION ALL SELECT 2, 4, 9, 7, '2026-11-28', '16:00:00', 'cancelado'
            UNION ALL SELECT 1, 10, 5, 3, '2026-11-28', '16:30:00', 'concluido'
            UNION ALL SELECT 3, 15, 13, 14, '2026-11-28', '17:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 8, 6, '2026-11-30', '09:00:00', 'concluido'
            UNION ALL SELECT 2, 16, 8, 10, '2026-11-30', '09:30:00', 'concluido'
            UNION ALL SELECT 1, 15, 5, 4, '2026-11-30', '10:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 9, 7, '2026-11-30', '10:30:00', 'concluido'
            UNION ALL SELECT 3, 11, 13, 14, '2026-11-30', '11:00:00', 'concluido'
            UNION ALL SELECT 1, 11, 3, 2, '2026-11-30', '13:00:00', 'concluido'
            UNION ALL SELECT 1, 11, 5, 5, '2026-11-30', '14:30:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 4, '2026-11-30', '15:00:00', 'concluido'
            UNION ALL SELECT 3, 4, 14, 11, '2026-11-30', '16:00:00', 'concluido'
            UNION ALL SELECT 2, 4, 8, 6, '2026-11-30', '17:30:00', 'concluido'
            UNION ALL SELECT 2, 6, 9, 6, '2026-12-01', '10:00:00', 'concluido'
            UNION ALL SELECT 3, 15, 14, 13, '2026-12-01', '10:30:00', 'concluido'
            UNION ALL SELECT 3, 6, 13, 11, '2026-12-01', '11:30:00', 'concluido'
            UNION ALL SELECT 3, 6, 13, 12, '2026-12-01', '12:00:00', 'concluido'
            UNION ALL SELECT 1, 10, 3, 1, '2026-12-01', '12:30:00', 'concluido'
            UNION ALL SELECT 2, 4, 9, 9, '2026-12-01', '12:30:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 1, '2026-12-01', '13:30:00', 'concluido'
            UNION ALL SELECT 3, 11, 13, 11, '2026-12-01', '14:00:00', 'concluido'
            UNION ALL SELECT 3, 10, 14, 12, '2026-12-01', '14:00:00', 'concluido'
            UNION ALL SELECT 1, 4, 3, 5, '2026-12-01', '15:00:00', 'cancelado'
            UNION ALL SELECT 2, 6, 8, 6, '2026-12-01', '15:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 8, 10, '2026-12-01', '15:30:00', 'concluido'
            UNION ALL SELECT 3, 4, 14, 15, '2026-12-01', '16:30:00', 'concluido'
            UNION ALL SELECT 1, 16, 3, 2, '2026-12-01', '17:00:00', 'concluido'
            UNION ALL SELECT 1, 6, 5, 1, '2026-12-01', '17:00:00', 'cancelado'
            UNION ALL SELECT 2, 16, 9, 7, '2026-12-02', '09:00:00', 'concluido'
            UNION ALL SELECT 2, 15, 8, 6, '2026-12-02', '11:00:00', 'concluido'
            UNION ALL SELECT 2, 4, 8, 7, '2026-12-02', '11:30:00', 'concluido'
            UNION ALL SELECT 2, 15, 9, 6, '2026-12-02', '11:30:00', 'concluido'
            UNION ALL SELECT 3, 11, 14, 11, '2026-12-02', '11:30:00', 'concluido'
            UNION ALL SELECT 1, 10, 3, 2, '2026-12-02', '12:30:00', 'concluido'
            UNION ALL SELECT 3, 6, 14, 14, '2026-12-02', '12:30:00', 'concluido'
            UNION ALL SELECT 2, 6, 8, 8, '2026-12-02', '13:30:00', 'concluido'
            UNION ALL SELECT 3, 4, 13, 12, '2026-12-02', '13:30:00', 'concluido'
            UNION ALL SELECT 2, 4, 9, 8, '2026-12-02', '14:30:00', 'concluido'
            UNION ALL SELECT 1, 10, 5, 3, '2026-12-02', '15:00:00', 'concluido'
            UNION ALL SELECT 1, 16, 5, 1, '2026-12-02', '16:00:00', 'cancelado'
            UNION ALL SELECT 1, 6, 3, 2, '2026-12-02', '17:00:00', 'cancelado'
            UNION ALL SELECT 3, 15, 13, 12, '2026-12-02', '17:00:00', 'concluido'
            UNION ALL SELECT 1, 16, 5, 1, '2026-12-02', '17:30:00', 'concluido'
            UNION ALL SELECT 3, 4, 14, 15, '2026-12-03', '09:00:00', 'concluido'
            UNION ALL SELECT 2, 4, 8, 10, '2026-12-03', '09:30:00', 'concluido'
            UNION ALL SELECT 2, 11, 9, 6, '2026-12-03', '09:30:00', 'concluido'
            UNION ALL SELECT 3, 15, 13, 12, '2026-12-03', '09:30:00', 'concluido'
            UNION ALL SELECT 2, 6, 9, 6, '2026-12-03', '10:30:00', 'concluido'
            UNION ALL SELECT 3, 4, 14, 11, '2026-12-03', '10:30:00', 'concluido'
            UNION ALL SELECT 1, 11, 3, 5, '2026-12-03', '11:00:00', 'concluido'
            UNION ALL SELECT 1, 6, 5, 1, '2026-12-03', '11:00:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 3, '2026-12-03', '11:30:00', 'concluido'
            UNION ALL SELECT 1, 16, 3, 3, '2026-12-03', '12:00:00', 'concluido'
            UNION ALL SELECT 3, 4, 14, 15, '2026-12-03', '13:00:00', 'concluido'
            UNION ALL SELECT 2, 11, 8, 6, '2026-12-03', '13:30:00', 'concluido'
            UNION ALL SELECT 2, 6, 8, 8, '2026-12-03', '14:00:00', 'concluido'
            UNION ALL SELECT 3, 4, 13, 11, '2026-12-03', '14:30:00', 'concluido'
            UNION ALL SELECT 1, 4, 5, 5, '2026-12-03', '15:00:00', 'concluido'
            UNION ALL SELECT 2, 4, 9, 10, '2026-12-03', '16:30:00', 'concluido'
            UNION ALL SELECT 1, 6, 3, 1, '2026-12-03', '17:00:00', 'concluido'
            UNION ALL SELECT 1, 15, 3, 1, '2026-12-04', '09:00:00', 'agendado'
            UNION ALL SELECT 2, 10, 8, 6, '2026-12-04', '09:00:00', 'agendado'
            UNION ALL SELECT 3, 4, 14, 12, '2026-12-04', '10:30:00', 'agendado'
            UNION ALL SELECT 1, 6, 5, 5, '2026-12-04', '11:00:00', 'agendado'
            UNION ALL SELECT 2, 15, 9, 10, '2026-12-04', '11:30:00', 'agendado'
            UNION ALL SELECT 3, 11, 14, 12, '2026-12-04', '11:30:00', 'agendado'
            UNION ALL SELECT 1, 10, 3, 1, '2026-12-04', '12:30:00', 'agendado'
            UNION ALL SELECT 3, 11, 13, 11, '2026-12-04', '12:30:00', 'agendado'
            UNION ALL SELECT 3, 16, 13, 12, '2026-12-04', '13:00:00', 'agendado'
            UNION ALL SELECT 3, 4, 13, 13, '2026-12-04', '14:00:00', 'agendado'
            UNION ALL SELECT 3, 11, 14, 12, '2026-12-04', '14:00:00', 'agendado'
            UNION ALL SELECT 2, 15, 8, 6, '2026-12-04', '15:00:00', 'agendado'
            UNION ALL SELECT 2, 11, 9, 6, '2026-12-04', '16:00:00', 'agendado'
            UNION ALL SELECT 1, 11, 3, 1, '2026-12-04', '17:00:00', 'agendado'
            UNION ALL SELECT 1, 16, 5, 1, '2026-12-04', '17:00:00', 'agendado'
            UNION ALL SELECT 2, 11, 8, 9, '2026-12-04', '17:30:00', 'agendado'
            UNION ALL SELECT 2, 4, 8, 7, '2026-12-05', '09:00:00', 'agendado'
            UNION ALL SELECT 1, 6, 3, 4, '2026-12-05', '09:30:00', 'agendado'
            UNION ALL SELECT 3, 6, 14, 11, '2026-12-05', '10:00:00', 'agendado'
            UNION ALL SELECT 1, 11, 3, 2, '2026-12-05', '11:00:00', 'agendado'
            UNION ALL SELECT 2, 6, 8, 7, '2026-12-05', '11:00:00', 'agendado'
            UNION ALL SELECT 2, 10, 9, 8, '2026-12-05', '11:00:00', 'agendado'
            UNION ALL SELECT 1, 4, 5, 1, '2026-12-05', '11:30:00', 'agendado'
            UNION ALL SELECT 3, 4, 13, 11, '2026-12-05', '13:30:00', 'agendado'
            UNION ALL SELECT 2, 10, 9, 6, '2026-12-05', '15:00:00', 'agendado'
            UNION ALL SELECT 3, 11, 14, 11, '2026-12-05', '15:00:00', 'agendado'
            UNION ALL SELECT 2, 15, 8, 10, '2026-12-05', '15:30:00', 'agendado'
            UNION ALL SELECT 1, 11, 5, 2, '2026-12-05', '16:00:00', 'agendado'
            UNION ALL SELECT 1, 4, 5, 1, '2026-12-05', '16:30:00', 'agendado'
            UNION ALL SELECT 2, 15, 9, 6, '2026-12-05', '16:30:00', 'agendado'
            UNION ALL SELECT 3, 11, 13, 12, '2026-12-05', '16:30:00', 'agendado'
            UNION ALL SELECT 3, 11, 14, 13, '2026-12-05', '17:00:00', 'cancelado'
            UNION ALL SELECT 1, 15, 3, 1, '2026-12-05', '17:30:00', 'agendado'
            UNION ALL SELECT 1, 16, 5, 1, '2026-12-07', '09:00:00', 'agendado'
            UNION ALL SELECT 2, 15, 9, 6, '2026-12-07', '09:30:00', 'agendado'
            UNION ALL SELECT 3, 4, 13, 11, '2026-12-07', '09:30:00', 'agendado'
            UNION ALL SELECT 1, 6, 3, 2, '2026-12-07', '10:00:00', 'agendado'
            UNION ALL SELECT 3, 15, 14, 12, '2026-12-07', '10:00:00', 'agendado'
            UNION ALL SELECT 1, 6, 3, 5, '2026-12-07', '10:30:00', 'agendado'
            UNION ALL SELECT 3, 4, 13, 11, '2026-12-07', '10:30:00', 'agendado'
            UNION ALL SELECT 2, 11, 8, 6, '2026-12-07', '11:00:00', 'agendado'
            UNION ALL SELECT 2, 11, 8, 7, '2026-12-07', '12:00:00', 'agendado'
            UNION ALL SELECT 1, 6, 5, 1, '2026-12-07', '13:30:00', 'agendado'
            UNION ALL SELECT 1, 6, 5, 3, '2026-12-07', '14:30:00', 'agendado'
            UNION ALL SELECT 2, 15, 9, 6, '2026-12-07', '14:30:00', 'cancelado'
            UNION ALL SELECT 3, 11, 14, 14, '2026-12-07', '14:30:00', 'agendado'
            UNION ALL SELECT 2, 16, 8, 6, '2026-12-07', '15:30:00', 'agendado'
            UNION ALL SELECT 3, 10, 13, 11, '2026-12-07', '17:00:00', 'agendado'
            UNION ALL SELECT 1, 4, 3, 1, '2026-12-08', '09:00:00', 'agendado'
            UNION ALL SELECT 2, 16, 8, 6, '2026-12-08', '09:30:00', 'agendado'
            UNION ALL SELECT 2, 15, 8, 9, '2026-12-08', '10:00:00', 'agendado'
            UNION ALL SELECT 1, 4, 5, 1, '2026-12-08', '11:00:00', 'agendado'
            UNION ALL SELECT 3, 10, 14, 13, '2026-12-08', '11:00:00', 'agendado'
            UNION ALL SELECT 2, 6, 9, 6, '2026-12-08', '12:30:00', 'agendado'
            UNION ALL SELECT 1, 10, 3, 1, '2026-12-08', '13:00:00', 'agendado'
            UNION ALL SELECT 3, 4, 14, 13, '2026-12-08', '13:00:00', 'agendado'
            UNION ALL SELECT 3, 6, 13, 12, '2026-12-08', '13:30:00', 'agendado'
            UNION ALL SELECT 1, 16, 3, 2, '2026-12-08', '14:00:00', 'cancelado'
            UNION ALL SELECT 2, 6, 8, 6, '2026-12-08', '14:00:00', 'agendado'
            UNION ALL SELECT 3, 10, 13, 11, '2026-12-08', '15:00:00', 'agendado'
            UNION ALL SELECT 3, 4, 14, 11, '2026-12-08', '15:30:00', 'cancelado'
            UNION ALL SELECT 2, 15, 9, 8, '2026-12-08', '16:00:00', 'agendado'
            UNION ALL SELECT 1, 10, 5, 5, '2026-12-08', '16:30:00', 'agendado'
            UNION ALL SELECT 3, 4, 13, 11, '2026-12-08', '17:00:00', 'agendado'
            UNION ALL SELECT 3, 6, 14, 15, '2026-12-09', '09:00:00', 'agendado'
            UNION ALL SELECT 1, 10, 5, 3, '2026-12-09', '10:00:00', 'agendado'
            UNION ALL SELECT 3, 15, 13, 15, '2026-12-09', '10:30:00', 'agendado'
            UNION ALL SELECT 1, 6, 5, 3, '2026-12-09', '12:00:00', 'agendado'
            UNION ALL SELECT 2, 4, 9, 6, '2026-12-09', '13:00:00', 'cancelado'
            UNION ALL SELECT 1, 6, 3, 2, '2026-12-09', '13:30:00', 'agendado'
            UNION ALL SELECT 2, 16, 8, 7, '2026-12-09', '13:30:00', 'agendado'
            UNION ALL SELECT 2, 11, 9, 9, '2026-12-09', '14:00:00', 'cancelado'
            UNION ALL SELECT 3, 6, 14, 11, '2026-12-09', '14:00:00', 'agendado'
            UNION ALL SELECT 3, 10, 13, 11, '2026-12-09', '14:30:00', 'agendado'
            UNION ALL SELECT 2, 16, 8, 7, '2026-12-09', '15:00:00', 'agendado'
            UNION ALL SELECT 3, 10, 14, 13, '2026-12-09', '15:00:00', 'agendado'
            UNION ALL SELECT 2, 4, 9, 6, '2026-12-09', '15:30:00', 'cancelado'
            UNION ALL SELECT 2, 11, 8, 6, '2026-12-09', '16:00:00', 'agendado'
            UNION ALL SELECT 1, 10, 3, 1, '2026-12-09', '16:30:00', 'agendado'
            UNION ALL SELECT 3, 4, 13, 11, '2026-12-09', '17:30:00', 'cancelado'
            UNION ALL SELECT 2, 15, 9, 6, '2026-12-10', '10:00:00', 'agendado'
            UNION ALL SELECT 3, 11, 14, 11, '2026-12-10', '10:00:00', 'agendado'
            UNION ALL SELECT 3, 16, 14, 11, '2026-12-10', '10:30:00', 'agendado'
            UNION ALL SELECT 2, 15, 9, 6, '2026-12-10', '11:00:00', 'agendado'
            UNION ALL SELECT 3, 15, 13, 12, '2026-12-10', '11:30:00', 'agendado'
            UNION ALL SELECT 2, 11, 9, 7, '2026-12-10', '12:00:00', 'agendado'
            UNION ALL SELECT 2, 16, 8, 10, '2026-12-10', '13:30:00', 'agendado'
            UNION ALL SELECT 3, 15, 13, 11, '2026-12-10', '14:00:00', 'agendado'
            UNION ALL SELECT 1, 16, 3, 4, '2026-12-10', '14:30:00', 'agendado'
            UNION ALL SELECT 3, 11, 13, 13, '2026-12-10', '14:30:00', 'agendado'
            UNION ALL SELECT 1, 16, 5, 1, '2026-12-10', '15:00:00', 'agendado'
            UNION ALL SELECT 2, 6, 8, 6, '2026-12-10', '15:00:00', 'agendado'
            UNION ALL SELECT 1, 11, 5, 2, '2026-12-10', '15:30:00', 'agendado'
            UNION ALL SELECT 1, 15, 3, 3, '2026-12-10', '16:00:00', 'agendado'
            UNION ALL SELECT 2, 11, 8, 6, '2026-12-10', '17:00:00', 'agendado'
            UNION ALL SELECT 1, 16, 5, 2, '2026-12-10', '17:30:00', 'agendado'
            UNION ALL SELECT 2, 15, 8, 6, '2026-12-11', '09:30:00', 'agendado'
            UNION ALL SELECT 3, 16, 13, 15, '2026-12-11', '10:30:00', 'agendado'
            UNION ALL SELECT 1, 10, 5, 1, '2026-12-11', '11:30:00', 'agendado'
            UNION ALL SELECT 1, 11, 3, 1, '2026-12-11', '12:00:00', 'agendado'
            UNION ALL SELECT 2, 6, 9, 10, '2026-12-11', '12:00:00', 'agendado'
            UNION ALL SELECT 2, 10, 8, 8, '2026-12-11', '13:00:00', 'agendado'
            UNION ALL SELECT 1, 11, 5, 2, '2026-12-11', '13:30:00', 'agendado'
            UNION ALL SELECT 2, 6, 9, 7, '2026-12-11', '13:30:00', 'agendado'
            UNION ALL SELECT 3, 11, 13, 13, '2026-12-11', '14:00:00', 'agendado'
            UNION ALL SELECT 3, 15, 14, 14, '2026-12-11', '14:00:00', 'agendado'
            UNION ALL SELECT 1, 11, 3, 2, '2026-12-11', '15:00:00', 'agendado'
            UNION ALL SELECT 3, 4, 14, 11, '2026-12-11', '16:30:00', 'cancelado'
            UNION ALL SELECT 1, 11, 5, 5, '2026-12-11', '17:30:00', 'agendado'
            UNION ALL SELECT 1, 6, 5, 5, '2026-12-12', '09:30:00', 'agendado'
            UNION ALL SELECT 2, 11, 9, 10, '2026-12-12', '09:30:00', 'agendado'
            UNION ALL SELECT 1, 4, 3, 1, '2026-12-12', '10:00:00', 'agendado'
            UNION ALL SELECT 3, 15, 14, 13, '2026-12-12', '10:30:00', 'agendado'
            UNION ALL SELECT 3, 6, 13, 14, '2026-12-12', '11:30:00', 'agendado'
            UNION ALL SELECT 1, 16, 3, 1, '2026-12-12', '13:30:00', 'agendado'
            UNION ALL SELECT 2, 11, 8, 8, '2026-12-12', '13:30:00', 'agendado'
            UNION ALL SELECT 1, 15, 5, 1, '2026-12-12', '14:00:00', 'agendado'
            UNION ALL SELECT 3, 10, 13, 11, '2026-12-12', '14:00:00', 'agendado'
            UNION ALL SELECT 2, 6, 8, 10, '2026-12-12', '14:30:00', 'agendado'
            UNION ALL SELECT 3, 10, 14, 14, '2026-12-12', '14:30:00', 'agendado'
            UNION ALL SELECT 2, 6, 9, 10, '2026-12-12', '17:00:00', 'agendado'
            UNION ALL SELECT 3, 10, 13, 11, '2026-12-12', '17:00:00', 'agendado'
            UNION ALL SELECT 3, 16, 13, 11, '2026-12-14', '09:30:00', 'agendado'
            UNION ALL SELECT 3, 15, 14, 12, '2026-12-14', '09:30:00', 'agendado'
            UNION ALL SELECT 1, 11, 5, 5, '2026-12-14', '10:00:00', 'agendado'
            UNION ALL SELECT 2, 16, 8, 8, '2026-12-14', '10:00:00', 'agendado'
            UNION ALL SELECT 1, 15, 5, 3, '2026-12-14', '11:30:00', 'agendado'
            UNION ALL SELECT 2, 4, 8, 7, '2026-12-14', '12:00:00', 'agendado'
            UNION ALL SELECT 1, 10, 3, 2, '2026-12-14', '12:30:00', 'agendado'
            UNION ALL SELECT 1, 16, 3, 5, '2026-12-14', '14:00:00', 'agendado'
            UNION ALL SELECT 1, 4, 3, 1, '2026-12-14', '14:30:00', 'agendado'
            UNION ALL SELECT 2, 15, 9, 6, '2026-12-14', '15:30:00', 'agendado'
            UNION ALL SELECT 3, 6, 14, 11, '2026-12-14', '16:00:00', 'agendado'
            UNION ALL SELECT 2, 11, 9, 10, '2026-12-14', '16:30:00', 'agendado'
            UNION ALL SELECT 2, 6, 9, 9, '2026-12-14', '17:30:00', 'agendado'
            UNION ALL SELECT 3, 16, 13, 12, '2026-12-14', '17:30:00', 'agendado'
            UNION ALL SELECT 2, 11, 9, 6, '2026-12-15', '09:00:00', 'agendado'
            UNION ALL SELECT 3, 6, 14, 13, '2026-12-15', '09:30:00', 'cancelado'
            UNION ALL SELECT 2, 15, 8, 7, '2026-12-15', '10:00:00', 'cancelado'
            UNION ALL SELECT 1, 10, 5, 1, '2026-12-15', '10:30:00', 'agendado'
            UNION ALL SELECT 3, 11, 14, 12, '2026-12-15', '10:30:00', 'agendado'
            UNION ALL SELECT 2, 11, 8, 8, '2026-12-15', '11:00:00', 'agendado'
            UNION ALL SELECT 2, 15, 9, 7, '2026-12-15', '12:00:00', 'agendado'
            UNION ALL SELECT 2, 4, 9, 8, '2026-12-15', '12:30:00', 'agendado'
            UNION ALL SELECT 1, 16, 5, 2, '2026-12-15', '13:00:00', 'agendado'
            UNION ALL SELECT 1, 16, 3, 1, '2026-12-15', '13:30:00', 'agendado'
            UNION ALL SELECT 2, 11, 8, 10, '2026-12-15', '14:00:00', 'agendado'
            UNION ALL SELECT 3, 4, 13, 15, '2026-12-15', '15:00:00', 'agendado'
            UNION ALL SELECT 1, 10, 3, 1, '2026-12-15', '16:30:00', 'cancelado'
            UNION ALL SELECT 3, 11, 13, 12, '2026-12-15', '16:30:00', 'agendado'
            UNION ALL SELECT 3, 6, 14, 12, '2026-12-15', '17:00:00', 'agendado'
            UNION ALL SELECT 1, 4, 3, 2, '2026-12-15', '17:30:00', 'agendado'
            UNION ALL SELECT 2, 4, 8, 7, '2026-12-16', '10:00:00', 'agendado'
            UNION ALL SELECT 2, 11, 9, 6, '2026-12-16', '10:30:00', 'agendado'
            UNION ALL SELECT 3, 11, 14, 11, '2026-12-16', '11:30:00', 'agendado'
            UNION ALL SELECT 3, 16, 13, 13, '2026-12-16', '12:00:00', 'agendado'
            UNION ALL SELECT 1, 11, 5, 1, '2026-12-16', '12:30:00', 'cancelado'
            UNION ALL SELECT 1, 4, 5, 3, '2026-12-16', '13:00:00', 'agendado'
            UNION ALL SELECT 2, 10, 8, 6, '2026-12-16', '13:30:00', 'agendado'
            UNION ALL SELECT 2, 10, 9, 10, '2026-12-16', '14:00:00', 'agendado'
            UNION ALL SELECT 1, 16, 3, 1, '2026-12-16', '15:30:00', 'agendado'
            UNION ALL SELECT 3, 11, 13, 12, '2026-12-16', '15:30:00', 'agendado'
            UNION ALL SELECT 3, 10, 14, 13, '2026-12-16', '15:30:00', 'agendado'
            UNION ALL SELECT 1, 16, 5, 1, '2026-12-16', '16:30:00', 'agendado'
            UNION ALL SELECT 3, 6, 14, 11, '2026-12-16', '16:30:00', 'agendado'
            UNION ALL SELECT 1, 6, 3, 1, '2026-12-16', '17:30:00', 'cancelado'
        ) t
    ) u
    JOIN servicos s ON s.id_servico = u.id_servico
) z;

-- SENHA DE TODOS OS USUÁRIOS DE TESTE: 123456
UPDATE usuarios SET senha = '$2b$12$5J5X8dHNLcz2rek.Lefwq.dy/5tM6hT44d7TPwhafyxu77lXmA4Xe' WHERE id_usuario > 0;