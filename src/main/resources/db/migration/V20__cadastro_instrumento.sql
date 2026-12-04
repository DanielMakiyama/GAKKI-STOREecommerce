-- Cadastro de instrumentos pelo administrador (RF0011 a RF0016).
--
-- RN0011 lista os dados obrigatórios do livro. A correspondência para o
-- domínio de instrumentos é: título → nome, autor/editora → fabricante,
-- sinopse → descrição, ano → ano de fabricação, ISBN/código de barras →
-- código de barras (EAN-13), categoria e grupo de precificação já
-- existiam, e as dimensões (altura, largura, profundidade e peso) entram
-- aqui. Número de páginas e edição não têm equivalente em instrumento.
--
-- As colunas nascem aceitando NULL porque, num banco novo, esta migration
-- roda ANTES da massa de demonstração (V999), que não conhece as colunas.
-- A V1003 preenche os instrumentos da massa e só então aplica o NOT NULL.

ALTER TABLE instrumento
    ADD COLUMN codigo_barras   VARCHAR(13),
    ADD COLUMN peso_kg         NUMERIC(6, 2),
    ADD COLUMN altura_cm       NUMERIC(6, 1),
    ADD COLUMN largura_cm      NUMERIC(6, 1),
    ADD COLUMN profundidade_cm NUMERIC(6, 1);

ALTER TABLE instrumento
    ADD CONSTRAINT uk_instrumento_codigo_barras UNIQUE (codigo_barras),
    ADD CONSTRAINT ck_instrumento_codigo_barras CHECK (codigo_barras ~ '^[0-9]{13}$'),
    ADD CONSTRAINT ck_instrumento_dimensoes_positivas
        CHECK (peso_kg > 0 AND altura_cm > 0 AND largura_cm > 0 AND profundidade_cm > 0);

COMMENT ON COLUMN instrumento.codigo_barras   IS 'Código de barras EAN-13, único (RN0011)';
COMMENT ON COLUMN instrumento.peso_kg         IS 'Peso em quilogramas (RN0011 — dimensões)';
COMMENT ON COLUMN instrumento.altura_cm       IS 'Altura em centímetros (RN0011 — dimensões)';
COMMENT ON COLUMN instrumento.largura_cm      IS 'Largura em centímetros (RN0011 — dimensões)';
COMMENT ON COLUMN instrumento.profundidade_cm IS 'Profundidade em centímetros (RN0011 — dimensões)';
COMMENT ON COLUMN instrumento.ativo           IS 'FALSE = inativado (RF0012, RF0013); toda mudança fica em historico_status_instrumento';

-- RN0015, RN0016 e RN0017 — toda inativação e toda ativação guardam uma
-- categoria e uma justificativa. A inativação automática (RF0013) é
-- sempre FORA_DE_MERCADO, e o CHECK garante isso no próprio banco.
CREATE TABLE historico_status_instrumento (
    id             BIGSERIAL    NOT NULL,
    instrumento_id BIGINT       NOT NULL,
    tipo           VARCHAR(10)  NOT NULL,
    categoria      VARCHAR(30)  NOT NULL,
    justificativa  VARCHAR(255) NOT NULL,
    automatica     BOOLEAN      NOT NULL DEFAULT FALSE,
    usuario_email  VARCHAR(150),
    criado_em      TIMESTAMPTZ  NOT NULL DEFAULT now(),

    CONSTRAINT pk_historico_status_instrumento PRIMARY KEY (id),
    CONSTRAINT fk_historico_status_instrumento FOREIGN KEY (instrumento_id) REFERENCES instrumento (id),
    CONSTRAINT ck_historico_status_tipo CHECK (tipo IN ('INATIVACAO', 'ATIVACAO')),
    CONSTRAINT ck_historico_status_categoria CHECK (
        (tipo = 'INATIVACAO' AND categoria IN ('FORA_DE_MERCADO', 'DESCONTINUADO', 'DEFEITO_OU_RECALL',
                                               'CADASTRO_INCORRETO', 'OUTRO'))
     OR (tipo = 'ATIVACAO'   AND categoria IN ('RETORNO_AO_MERCADO', 'REPOSICAO_DE_ESTOQUE',
                                               'CADASTRO_CORRIGIDO', 'OUTRO'))),
    CONSTRAINT ck_historico_status_automatica CHECK (
        NOT automatica OR (tipo = 'INATIVACAO' AND categoria = 'FORA_DE_MERCADO')),
    CONSTRAINT ck_historico_status_justificativa CHECK (length(trim(justificativa)) > 0)
);

CREATE INDEX ix_historico_status_instrumento ON historico_status_instrumento (instrumento_id, criado_em DESC);

COMMENT ON TABLE  historico_status_instrumento            IS 'Ativações e inativações de instrumento com categoria e justificativa (RN0015, RN0016, RN0017)';
COMMENT ON COLUMN historico_status_instrumento.automatica IS 'TRUE = inativação automática da RF0013, sempre FORA_DE_MERCADO (RN0016)';
COMMENT ON COLUMN historico_status_instrumento.usuario_email IS 'Quem executou; NULL quando foi a rotina agendada';

-- RN0014 — preço abaixo da margem só com autorização do gerente de
-- vendas. Cada autorização concedida fica registrada: quem pediu, qual
-- gerente autorizou e de quanto para quanto o preço foi.
CREATE TABLE autorizacao_preco (
    id                BIGSERIAL     NOT NULL,
    instrumento_id    BIGINT        NOT NULL,
    valor_anterior    NUMERIC(12, 2) NOT NULL,
    valor_novo        NUMERIC(12, 2) NOT NULL,
    valor_minimo      NUMERIC(12, 2) NOT NULL,
    gerente_email     VARCHAR(150)  NOT NULL,
    solicitante_email VARCHAR(150),
    criado_em         TIMESTAMPTZ   NOT NULL DEFAULT now(),

    CONSTRAINT pk_autorizacao_preco PRIMARY KEY (id),
    CONSTRAINT fk_autorizacao_preco_instrumento FOREIGN KEY (instrumento_id) REFERENCES instrumento (id),
    CONSTRAINT ck_autorizacao_preco_abaixo_da_margem CHECK (valor_novo < valor_minimo),
    CONSTRAINT ck_autorizacao_preco_nao_negativo CHECK (valor_novo >= 0)
);

CREATE INDEX ix_autorizacao_preco_instrumento ON autorizacao_preco (instrumento_id);

COMMENT ON TABLE autorizacao_preco IS 'Preços abaixo da margem do grupo autorizados pelo gerente de vendas (RN0014)';
