-- ============================================================
-- Massa de demonstração do cadastro de instrumentos (RF0011 a RF0016,
-- RN0011, RN0014 a RN0017).
--
-- Numerada depois das outras massas pelo mesmo motivo da V999: num banco
-- novo, roda depois que os 34 instrumentos já existem.
--
-- SENHA (BCrypt, RNF0033):
--   gerente@gakkistore.com    Gerente@2026
-- ============================================================

-- ------------------------------------------------------------
-- RN0011 — dados obrigatórios dos instrumentos da massa.
--
-- Código de barras EAN-13 derivado do código do instrumento
-- (INST-0001 → 7890000000001), para ser único e fácil de achar no teste.
-- Dimensões e peso típicos de cada tipo de instrumento, pelo começo do
-- nome. O ELSE garante que nenhum fique sem valor antes do NOT NULL.
-- ------------------------------------------------------------
UPDATE instrumento
SET codigo_barras = '78900000' || lpad(substring(codigo FROM 6), 5, '0')
WHERE codigo_barras IS NULL;

UPDATE instrumento i
SET peso_kg = d.peso, altura_cm = d.altura, largura_cm = d.largura, profundidade_cm = d.profundidade
FROM (
    SELECT id,
        CASE
            WHEN nome LIKE 'Guitarra%'      THEN ARRAY[3.60, 100.0, 35.0,  6.0]
            WHEN nome LIKE 'Baixo%'         THEN ARRAY[4.20, 115.0, 35.0,  6.0]
            WHEN nome LIKE 'Violão%'        THEN ARRAY[2.00, 102.0, 38.0, 12.0]
            WHEN nome LIKE 'Piano%'         THEN ARRAY[11.50, 15.0, 133.0, 30.0]
            WHEN nome LIKE 'Teclado%'       THEN ARRAY[5.00, 12.0, 95.0, 30.0]
            WHEN nome LIKE 'Sintetizador%'  THEN ARRAY[5.20, 12.0, 100.0, 30.0]
            WHEN nome LIKE 'Controlador%'   THEN ARRAY[0.80,  5.0, 35.0, 18.0]
            WHEN nome LIKE 'Pedal%'         THEN ARRAY[0.40,  5.9, 12.9,  7.3]
            WHEN nome LIKE 'Interface%'     THEN ARRAY[0.50,  5.0, 18.0, 11.0]
            WHEN nome LIKE 'Amplificador%'  THEN ARRAY[11.00, 40.0, 38.0, 22.0]
            WHEN nome LIKE 'Microfone%'     THEN ARRAY[0.35, 16.0,  5.0,  5.0]
            WHEN nome LIKE 'Fone%'          THEN ARRAY[0.29, 20.0, 18.0,  8.0]
            WHEN nome LIKE 'Cabo%'          THEN ARRAY[0.30, 15.0, 15.0,  5.0]
            WHEN nome LIKE 'Palhetas%'      THEN ARRAY[0.02,  8.0,  6.0,  1.0]
            WHEN nome LIKE 'Afinador%'      THEN ARRAY[0.05,  8.0,  5.0,  4.0]
            WHEN nome LIKE 'Capotraste%'    THEN ARRAY[0.05,  9.0,  6.0,  3.0]
            WHEN nome LIKE '%Cordas%' OR nome LIKE 'Encordoamento%'
                                            THEN ARRAY[0.06, 12.0, 12.0,  1.0]
            ELSE                                 ARRAY[1.00, 30.0, 30.0, 10.0]
        END AS v
    FROM instrumento
) x
CROSS JOIN LATERAL (SELECT x.v[1] AS peso, x.v[2] AS altura, x.v[3] AS largura, x.v[4] AS profundidade) d
WHERE i.id = x.id AND i.peso_kg IS NULL;

-- ------------------------------------------------------------
-- Grupos de precificação adicionais, para o formulário de cadastro ter
-- escolha real e a RN0014 poder ser demonstrada com margens diferentes.
-- Nenhum instrumento da massa muda de grupo.
-- ------------------------------------------------------------
INSERT INTO grupo_precificacao (nome, margem_percentual, ativo) VALUES
  ('Premium 30%',    30.00, TRUE),
  ('Acessórios 60%', 60.00, TRUE)
ON CONFLICT (nome) DO NOTHING;

-- ------------------------------------------------------------
-- RN0014 — o gerente de vendas que autoriza preço abaixo da margem.
-- O papel GERENTE_VENDAS já existia desde a V1; faltava o usuário.
-- ------------------------------------------------------------
INSERT INTO usuario (email, senha, papel, ativo) VALUES
  ('gerente@gakkistore.com', '$2b$10$EAIH1AH0CrFkZsE3Rkqw3uK2Ib9GdtQ/bB/pBEVXXhohYlxiQOTJ6', 'GERENTE_VENDAS', TRUE)
ON CONFLICT (email) DO NOTHING;

-- ------------------------------------------------------------
-- Dois instrumentos para a demonstração:
--
-- INST-0035 — candidato da inativação automática (RF0013): sem estoque,
--   sem nenhuma venda, preço abaixo do parâmetro (R$ 100,00) e cadastrado
--   há mais de 30 dias. Fica ativo até a rotina rodar.
-- INST-0036 — já inativado à mão, com categoria e justificativa (RN0015),
--   para a ativação (RF0016, RN0017) ser demonstrada sem preparar nada.
-- ------------------------------------------------------------
INSERT INTO instrumento (codigo, nome, descricao, fabricante_id, grupo_precificacao_id,
                         ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em,
                         codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm)
VALUES
  ('INST-0035', 'Afinador Snark SN-5 (modelo 2019)',
   'Afinador cromático de clipe para violão, guitarra e baixo. Modelo antigo, sem reposição pelo fabricante.',
   (SELECT id FROM fabricante WHERE nome = 'Snark'),
   (SELECT id FROM grupo_precificacao WHERE nome = 'Padrão 40%'),
   2019, 45.00, 0, TRUE, TIMESTAMPTZ '2025-03-10 10:00:00-03',
   '7890000000035', 0.05, 8.0, 5.0, 4.0),

  ('INST-0036', 'Pedal Boss DS-2 Turbo Distortion',
   'Pedal de distorção com dois modos (I e II) e ganho extra no modo Turbo.',
   (SELECT id FROM fabricante WHERE nome = 'Boss'),
   (SELECT id FROM grupo_precificacao WHERE nome = 'Padrão 40%'),
   2020, 770.00, 0, FALSE, TIMESTAMPTZ '2025-02-01 10:00:00-03',
   '7890000000036', 0.40, 5.9, 12.9, 7.3)
ON CONFLICT (codigo) DO NOTHING;

INSERT INTO instrumento_categoria (instrumento_id, categoria_id)
SELECT i.id, c.id
FROM instrumento i
JOIN categoria c ON c.nome = CASE i.codigo WHEN 'INST-0035' THEN 'Acessórios' ELSE 'Pedais' END
WHERE i.codigo IN ('INST-0035', 'INST-0036')
ON CONFLICT DO NOTHING;

INSERT INTO historico_status_instrumento (instrumento_id, tipo, categoria, justificativa,
                                          automatica, usuario_email, criado_em)
SELECT id, 'INATIVACAO', 'DESCONTINUADO',
       'Modelo descontinuado pela Boss; o fornecedor não tem mais reposição.',
       FALSE, 'admin@gakkistore.com', TIMESTAMPTZ '2025-09-15 14:30:00-03'
FROM instrumento
WHERE codigo = 'INST-0036'
  AND NOT EXISTS (SELECT 1 FROM historico_status_instrumento h
                  WHERE h.instrumento_id = instrumento.id);

SELECT setval('seq_codigo_instrumento', GREATEST((SELECT last_value FROM seq_codigo_instrumento), 36));

-- ------------------------------------------------------------
-- RN0011 — a partir daqui todo instrumento precisa dos dados completos.
-- ------------------------------------------------------------
ALTER TABLE instrumento
    ALTER COLUMN codigo_barras   SET NOT NULL,
    ALTER COLUMN peso_kg         SET NOT NULL,
    ALTER COLUMN altura_cm       SET NOT NULL,
    ALTER COLUMN largura_cm      SET NOT NULL,
    ALTER COLUMN profundidade_cm SET NOT NULL;
