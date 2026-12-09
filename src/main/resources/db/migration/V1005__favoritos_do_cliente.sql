-- Instrumentos que o cliente curtiu.
--
-- Até aqui os favoritos moravam só no navegador (localStorage), numa lista
-- única: quem trocasse de conta no mesmo navegador via os favoritos da conta
-- anterior, e nada acompanhava o cliente em outro aparelho. Agora cada
-- favorito pertence a um cliente.
--
-- Guarda só o par cliente/instrumento: preço e estoque continuam vindo do
-- catálogo, sempre atuais. O UNIQUE faz de "curtir de novo" uma operação
-- inofensiva, mesmo com duas abas ou dois cliques ao mesmo tempo.

CREATE TABLE favorito (
    id             BIGSERIAL   NOT NULL,
    cliente_id     BIGINT      NOT NULL,
    instrumento_id BIGINT      NOT NULL,
    criado_em      TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT pk_favorito             PRIMARY KEY (id),
    CONSTRAINT fk_favorito_cliente     FOREIGN KEY (cliente_id)     REFERENCES cliente (id),
    CONSTRAINT fk_favorito_instrumento FOREIGN KEY (instrumento_id) REFERENCES instrumento (id),
    CONSTRAINT ux_favorito_par         UNIQUE (cliente_id, instrumento_id)
);

-- A lista do cliente, do mais recente para o mais antigo.
CREATE INDEX ix_favorito_cliente ON favorito (cliente_id, criado_em DESC);

COMMENT ON TABLE  favorito           IS 'Instrumentos curtidos pelo cliente (lista de desejos)';
COMMENT ON COLUMN favorito.criado_em IS 'Quando o cliente curtiu; a lista é exibida do mais recente para o mais antigo';
