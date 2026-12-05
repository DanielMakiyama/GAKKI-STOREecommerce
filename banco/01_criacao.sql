-- =====================================================================
-- GAKKI STORE — 01_criacao.sql
-- Script de CRIAÇÃO do banco: tabelas, sequences, constraints, índices.
--
-- Gerado a partir das migrations Flyway V1 a V20 aplicadas num banco
-- vazio (pg_dump --schema-only). Inclui a tabela flyway_schema_history,
-- para que o backend reconheça o banco como já migrado.
--
-- Uso (banco VAZIO, criado antes — ver README):
--   psql -U gakki -d gakki -f 01_criacao.sql
--   psql -U gakki -d gakki -f 02_carga.sql
--
-- Alternativa equivalente: banco vazio + subir o backend. O Flyway
-- aplica as mesmas migrations e chega ao mesmo estado.
-- =====================================================================

--
-- PostgreSQL database dump
--


-- Dumped from database version 16.15 (Ubuntu 16.15-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.15 (Ubuntu 16.15-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: autorizacao_preco; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.autorizacao_preco (
    id bigint NOT NULL,
    instrumento_id bigint NOT NULL,
    valor_anterior numeric(12,2) NOT NULL,
    valor_novo numeric(12,2) NOT NULL,
    valor_minimo numeric(12,2) NOT NULL,
    gerente_email character varying(150) NOT NULL,
    solicitante_email character varying(150),
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_autorizacao_preco_abaixo_da_margem CHECK ((valor_novo < valor_minimo)),
    CONSTRAINT ck_autorizacao_preco_nao_negativo CHECK ((valor_novo >= (0)::numeric))
);


--
-- Name: TABLE autorizacao_preco; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.autorizacao_preco IS 'Preços abaixo da margem do grupo autorizados pelo gerente de vendas (RN0014)';


--
-- Name: autorizacao_preco_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.autorizacao_preco_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: autorizacao_preco_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.autorizacao_preco_id_seq OWNED BY public.autorizacao_preco.id;


--
-- Name: bandeira; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.bandeira (
    id bigint NOT NULL,
    nome character varying(40) NOT NULL,
    ativo boolean DEFAULT true NOT NULL
);


--
-- Name: TABLE bandeira; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.bandeira IS 'Domínio de bandeiras permitidas (RN0025)';


--
-- Name: COLUMN bandeira.ativo; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.bandeira.ativo IS 'Bandeira desativada não pode receber novos cartões, mas preserva os já cadastrados';


--
-- Name: bandeira_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.bandeira_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: bandeira_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.bandeira_id_seq OWNED BY public.bandeira.id;


--
-- Name: carrinho; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.carrinho (
    id bigint NOT NULL,
    cliente_id bigint NOT NULL,
    bloqueado_ate timestamp with time zone
);


--
-- Name: TABLE carrinho; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.carrinho IS 'Carrinho de compra do cliente, um por cliente (RF0031)';


--
-- Name: COLUMN carrinho.bloqueado_ate; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.carrinho.bloqueado_ate IS 'Fim do prazo de bloqueio, reiniciado a cada item incluído (RN0044)';


--
-- Name: carrinho_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.carrinho_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: carrinho_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.carrinho_id_seq OWNED BY public.carrinho.id;


--
-- Name: cartao; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cartao (
    id bigint NOT NULL,
    cliente_id bigint NOT NULL,
    bandeira_id bigint NOT NULL,
    apelido character varying(40) NOT NULL,
    ultimos_digitos character varying(4) NOT NULL,
    nome_titular character varying(100) NOT NULL,
    validade_mes smallint NOT NULL,
    validade_ano smallint NOT NULL,
    preferencial boolean DEFAULT false NOT NULL,
    CONSTRAINT ck_cartao_ano CHECK (((validade_ano >= 2000) AND (validade_ano <= 2100))),
    CONSTRAINT ck_cartao_digitos CHECK (((ultimos_digitos)::text ~ '^[0-9]{4}$'::text)),
    CONSTRAINT ck_cartao_mes CHECK (((validade_mes >= 1) AND (validade_mes <= 12)))
);


--
-- Name: TABLE cartao; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.cartao IS 'Cartões de crédito do cliente (RN0024, RN0025, RF0027)';


--
-- Name: COLUMN cartao.ultimos_digitos; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.cartao.ultimos_digitos IS 'Apenas os 4 últimos dígitos — número completo e CVV nunca são armazenados';


--
-- Name: COLUMN cartao.preferencial; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.cartao.preferencial IS 'Cartão sugerido por padrão no checkout (RF0027)';


--
-- Name: cartao_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.cartao_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: cartao_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.cartao_id_seq OWNED BY public.cartao.id;


--
-- Name: categoria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categoria (
    id bigint NOT NULL,
    nome character varying(80) NOT NULL
);


--
-- Name: TABLE categoria; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.categoria IS 'Categorias de instrumento (RN0012 — um instrumento pode ter mais de uma)';


--
-- Name: categoria_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.categoria_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: categoria_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.categoria_id_seq OWNED BY public.categoria.id;


--
-- Name: cliente; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cliente (
    id bigint NOT NULL,
    usuario_id bigint NOT NULL,
    codigo character varying(20) NOT NULL,
    nome character varying(150) NOT NULL,
    cpf character varying(11) NOT NULL,
    genero character varying(20) NOT NULL,
    data_nascimento date NOT NULL,
    telefone_tipo character varying(12) NOT NULL,
    telefone_ddd character varying(2) NOT NULL,
    telefone_numero character varying(9) NOT NULL,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    atualizado_em timestamp with time zone,
    CONSTRAINT ck_cliente_cpf_digitos CHECK (((cpf)::text ~ '^[0-9]{11}$'::text)),
    CONSTRAINT ck_cliente_ddd_digitos CHECK (((telefone_ddd)::text ~ '^[0-9]{2}$'::text)),
    CONSTRAINT ck_cliente_genero CHECK (((genero)::text = ANY ((ARRAY['MASCULINO'::character varying, 'FEMININO'::character varying, 'OUTRO'::character varying, 'NAO_INFORMADO'::character varying])::text[]))),
    CONSTRAINT ck_cliente_numero_digitos CHECK (((telefone_numero)::text ~ '^[0-9]{8,9}$'::text)),
    CONSTRAINT ck_cliente_telefone_tipo CHECK (((telefone_tipo)::text = ANY ((ARRAY['CELULAR'::character varying, 'RESIDENCIAL'::character varying, 'COMERCIAL'::character varying])::text[])))
);


--
-- Name: TABLE cliente; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.cliente IS 'Dados cadastrais obrigatórios do cliente (RN0026)';


--
-- Name: COLUMN cliente.codigo; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.cliente.codigo IS 'Código único no formato CLI-0001 (RNF0035)';


--
-- Name: COLUMN cliente.cpf; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.cliente.cpf IS 'Somente dígitos; a máscara é responsabilidade da tela';


--
-- Name: COLUMN cliente.telefone_tipo; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.cliente.telefone_tipo IS 'Telefone é composto por tipo, DDD e número (RN0026)';


--
-- Name: cliente_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.cliente_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: cliente_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.cliente_id_seq OWNED BY public.cliente.id;


--
-- Name: conversa_chat; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conversa_chat (
    id bigint NOT NULL,
    cliente_id bigint NOT NULL,
    iniciada_em timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: conversa_chat_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.conversa_chat_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: conversa_chat_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.conversa_chat_id_seq OWNED BY public.conversa_chat.id;


--
-- Name: cupom; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cupom (
    id bigint NOT NULL,
    codigo character varying(20) NOT NULL,
    tipo character varying(20) NOT NULL,
    cliente_id bigint NOT NULL,
    valor numeric(12,2) NOT NULL,
    utilizado boolean DEFAULT false NOT NULL,
    pedido_utilizacao_id bigint,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_cupom_tipo CHECK (((tipo)::text = ANY ((ARRAY['TROCA'::character varying, 'PROMOCIONAL'::character varying])::text[]))),
    CONSTRAINT ck_cupom_valor CHECK ((valor > (0)::numeric))
);


--
-- Name: TABLE cupom; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.cupom IS 'Cupons de troca e promocionais utilizáveis como forma de pagamento (RF0037)';


--
-- Name: COLUMN cupom.tipo; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.cupom.tipo IS 'TROCA ou PROMOCIONAL — RN0033 limita a 1 promocional por compra, sem limite documentado para cupons de troca';


--
-- Name: COLUMN cupom.utilizado; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.cupom.utilizado IS 'TRUE depois de consumido num pagamento; cupom usado não pode ser reaplicado';


--
-- Name: COLUMN cupom.pedido_utilizacao_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.cupom.pedido_utilizacao_id IS 'Pedido em que o cupom foi consumido; nulo enquanto não utilizado';


--
-- Name: cupom_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.cupom_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: cupom_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.cupom_id_seq OWNED BY public.cupom.id;


--
-- Name: endereco; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.endereco (
    id bigint NOT NULL,
    cliente_id bigint NOT NULL,
    apelido character varying(40) NOT NULL,
    tipo_residencia character varying(20) NOT NULL,
    tipo_logradouro character varying(20) NOT NULL,
    logradouro character varying(150) NOT NULL,
    numero character varying(10) NOT NULL,
    complemento character varying(60),
    bairro character varying(80) NOT NULL,
    cep character varying(8) NOT NULL,
    cidade character varying(80) NOT NULL,
    estado character varying(2) NOT NULL,
    pais character varying(60) DEFAULT 'Brasil'::character varying NOT NULL,
    observacoes character varying(255),
    entrega boolean DEFAULT true NOT NULL,
    cobranca boolean DEFAULT false NOT NULL,
    principal boolean DEFAULT false NOT NULL,
    CONSTRAINT ck_endereco_cep CHECK (((cep)::text ~ '^[0-9]{8}$'::text)),
    CONSTRAINT ck_endereco_estado CHECK (((estado)::text ~ '^[A-Z]{2}$'::text)),
    CONSTRAINT ck_endereco_principal_entrega CHECK (((NOT principal) OR entrega)),
    CONSTRAINT ck_endereco_tipo_logradouro CHECK (((tipo_logradouro)::text = ANY ((ARRAY['RUA'::character varying, 'AVENIDA'::character varying, 'TRAVESSA'::character varying, 'RODOVIA'::character varying, 'ALAMEDA'::character varying, 'PRACA'::character varying, 'ESTRADA'::character varying, 'OUTRO'::character varying])::text[]))),
    CONSTRAINT ck_endereco_tipo_residencia CHECK (((tipo_residencia)::text = ANY ((ARRAY['CASA'::character varying, 'APARTAMENTO'::character varying, 'CONDOMINIO'::character varying, 'CHACARA'::character varying, 'OUTRO'::character varying])::text[]))),
    CONSTRAINT ck_endereco_uso CHECK ((entrega OR cobranca))
);


--
-- Name: TABLE endereco; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.endereco IS 'Endereços de entrega e cobrança do cliente (RN0021, RN0022, RN0023)';


--
-- Name: COLUMN endereco.apelido; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.endereco.apelido IS 'Nome curto que identifica o endereço, ex.: Casa, Trabalho (RF0026)';


--
-- Name: COLUMN endereco.cep; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.endereco.cep IS 'Somente dígitos; a máscara é responsabilidade da tela';


--
-- Name: COLUMN endereco.observacoes; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.endereco.observacoes IS 'Único campo opcional previsto pela RN0023';


--
-- Name: COLUMN endereco.principal; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.endereco.principal IS 'Endereço de entrega sugerido por padrão no checkout';


--
-- Name: endereco_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.endereco_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: endereco_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.endereco_id_seq OWNED BY public.endereco.id;


--
-- Name: fabricante; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.fabricante (
    id bigint NOT NULL,
    nome character varying(80) NOT NULL
);


--
-- Name: TABLE fabricante; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.fabricante IS 'Fabricantes/marcas dos instrumentos cadastrados';


--
-- Name: fabricante_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.fabricante_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: fabricante_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.fabricante_id_seq OWNED BY public.fabricante.id;


--
-- Name: feedback_resposta; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.feedback_resposta (
    id bigint NOT NULL,
    mensagem_id bigint NOT NULL,
    cliente_id bigint NOT NULL,
    avaliacao character varying(10) NOT NULL,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    atualizado_em timestamp with time zone,
    CONSTRAINT ck_feedback_resposta_avaliacao CHECK (((avaliacao)::text = ANY ((ARRAY['UTIL'::character varying, 'NAO_UTIL'::character varying])::text[])))
);


--
-- Name: feedback_resposta_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.feedback_resposta_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: feedback_resposta_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.feedback_resposta_id_seq OWNED BY public.feedback_resposta.id;


--
-- Name: flyway_schema_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.flyway_schema_history (
    installed_rank integer NOT NULL,
    version character varying(50),
    description character varying(200) NOT NULL,
    type character varying(20) NOT NULL,
    script character varying(1000) NOT NULL,
    checksum integer,
    installed_by character varying(100) NOT NULL,
    installed_on timestamp without time zone DEFAULT now() NOT NULL,
    execution_time integer NOT NULL,
    success boolean NOT NULL
);


--
-- Name: fornecedor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.fornecedor (
    id bigint NOT NULL,
    nome character varying(120) NOT NULL
);


--
-- Name: TABLE fornecedor; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.fornecedor IS 'Fornecedores de lotes de estoque (RN0050), criado por find-or-create';


--
-- Name: fornecedor_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.fornecedor_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: fornecedor_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.fornecedor_id_seq OWNED BY public.fornecedor.id;


--
-- Name: grupo_precificacao; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.grupo_precificacao (
    id bigint NOT NULL,
    nome character varying(60) NOT NULL,
    margem_percentual numeric(5,2) NOT NULL,
    ativo boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_grupo_precificacao_margem CHECK ((margem_percentual >= (0)::numeric))
);


--
-- Name: TABLE grupo_precificacao; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.grupo_precificacao IS 'Grupos de margem de lucro aplicados ao cálculo do valor de venda (RN0013, RF0052)';


--
-- Name: COLUMN grupo_precificacao.margem_percentual; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.grupo_precificacao.margem_percentual IS 'Percentual aplicado sobre o maior custo registrado do instrumento (RN0051), ex.: 40.00 para 40%';


--
-- Name: grupo_precificacao_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.grupo_precificacao_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: grupo_precificacao_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.grupo_precificacao_id_seq OWNED BY public.grupo_precificacao.id;


--
-- Name: historico_status_instrumento; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.historico_status_instrumento (
    id bigint NOT NULL,
    instrumento_id bigint NOT NULL,
    tipo character varying(10) NOT NULL,
    categoria character varying(30) NOT NULL,
    justificativa character varying(255) NOT NULL,
    automatica boolean DEFAULT false NOT NULL,
    usuario_email character varying(150),
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_historico_status_automatica CHECK (((NOT automatica) OR (((tipo)::text = 'INATIVACAO'::text) AND ((categoria)::text = 'FORA_DE_MERCADO'::text)))),
    CONSTRAINT ck_historico_status_categoria CHECK (((((tipo)::text = 'INATIVACAO'::text) AND ((categoria)::text = ANY ((ARRAY['FORA_DE_MERCADO'::character varying, 'DESCONTINUADO'::character varying, 'DEFEITO_OU_RECALL'::character varying, 'CADASTRO_INCORRETO'::character varying, 'OUTRO'::character varying])::text[]))) OR (((tipo)::text = 'ATIVACAO'::text) AND ((categoria)::text = ANY ((ARRAY['RETORNO_AO_MERCADO'::character varying, 'REPOSICAO_DE_ESTOQUE'::character varying, 'CADASTRO_CORRIGIDO'::character varying, 'OUTRO'::character varying])::text[]))))),
    CONSTRAINT ck_historico_status_justificativa CHECK ((length(TRIM(BOTH FROM justificativa)) > 0)),
    CONSTRAINT ck_historico_status_tipo CHECK (((tipo)::text = ANY ((ARRAY['INATIVACAO'::character varying, 'ATIVACAO'::character varying])::text[])))
);


--
-- Name: TABLE historico_status_instrumento; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.historico_status_instrumento IS 'Ativações e inativações de instrumento com categoria e justificativa (RN0015, RN0016, RN0017)';


--
-- Name: COLUMN historico_status_instrumento.automatica; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.historico_status_instrumento.automatica IS 'TRUE = inativação automática da RF0013, sempre FORA_DE_MERCADO (RN0016)';


--
-- Name: COLUMN historico_status_instrumento.usuario_email; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.historico_status_instrumento.usuario_email IS 'Quem executou; NULL quando foi a rotina agendada';


--
-- Name: historico_status_instrumento_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.historico_status_instrumento_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: historico_status_instrumento_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.historico_status_instrumento_id_seq OWNED BY public.historico_status_instrumento.id;


--
-- Name: instrumento; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.instrumento (
    id bigint NOT NULL,
    codigo character varying(20) NOT NULL,
    nome character varying(150) NOT NULL,
    descricao character varying(500) NOT NULL,
    fabricante_id bigint NOT NULL,
    grupo_precificacao_id bigint NOT NULL,
    ano_fabricacao smallint NOT NULL,
    valor_venda numeric(12,2) DEFAULT 0 NOT NULL,
    quantidade_estoque integer DEFAULT 0 NOT NULL,
    ativo boolean DEFAULT true NOT NULL,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    codigo_barras character varying(13) NOT NULL,
    peso_kg numeric(6,2) NOT NULL,
    altura_cm numeric(6,1) NOT NULL,
    largura_cm numeric(6,1) NOT NULL,
    profundidade_cm numeric(6,1) NOT NULL,
    CONSTRAINT ck_instrumento_codigo_barras CHECK (((codigo_barras)::text ~ '^[0-9]{13}$'::text)),
    CONSTRAINT ck_instrumento_dimensoes_positivas CHECK (((peso_kg > (0)::numeric) AND (altura_cm > (0)::numeric) AND (largura_cm > (0)::numeric) AND (profundidade_cm > (0)::numeric))),
    CONSTRAINT ck_instrumento_estoque_nao_negativo CHECK ((quantidade_estoque >= 0)),
    CONSTRAINT ck_instrumento_valor_venda_nao_negativo CHECK ((valor_venda >= (0)::numeric))
);


--
-- Name: TABLE instrumento; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.instrumento IS 'Catálogo de instrumentos musicais (RF0011)';


--
-- Name: COLUMN instrumento.codigo; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.instrumento.codigo IS 'Código único no formato INST-0001';


--
-- Name: COLUMN instrumento.valor_venda; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.instrumento.valor_venda IS 'Recalculado a cada entrada em estoque, sobre o maior custo já registrado (RN0051)';


--
-- Name: COLUMN instrumento.quantidade_estoque; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.instrumento.quantidade_estoque IS 'Estoque disponível; nesta fase apenas lido para validar a RN0031 — nenhuma escrita decrementa a coluna (RF0053/RN0028 fora de escopo)';


--
-- Name: COLUMN instrumento.ativo; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.instrumento.ativo IS 'FALSE = inativado (RF0012, RF0013); toda mudança fica em historico_status_instrumento';


--
-- Name: COLUMN instrumento.codigo_barras; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.instrumento.codigo_barras IS 'Código de barras EAN-13, único (RN0011)';


--
-- Name: COLUMN instrumento.peso_kg; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.instrumento.peso_kg IS 'Peso em quilogramas (RN0011 — dimensões)';


--
-- Name: COLUMN instrumento.altura_cm; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.instrumento.altura_cm IS 'Altura em centímetros (RN0011 — dimensões)';


--
-- Name: COLUMN instrumento.largura_cm; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.instrumento.largura_cm IS 'Largura em centímetros (RN0011 — dimensões)';


--
-- Name: COLUMN instrumento.profundidade_cm; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.instrumento.profundidade_cm IS 'Profundidade em centímetros (RN0011 — dimensões)';


--
-- Name: instrumento_categoria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.instrumento_categoria (
    instrumento_id bigint NOT NULL,
    categoria_id bigint NOT NULL
);


--
-- Name: TABLE instrumento_categoria; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.instrumento_categoria IS 'Vínculo N:N entre instrumento e categoria (RN0012)';


--
-- Name: instrumento_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.instrumento_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: instrumento_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.instrumento_id_seq OWNED BY public.instrumento.id;


--
-- Name: item_carrinho; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.item_carrinho (
    id bigint NOT NULL,
    carrinho_id bigint NOT NULL,
    instrumento_id bigint NOT NULL,
    quantidade integer NOT NULL,
    valor_unitario numeric(12,2) NOT NULL,
    CONSTRAINT ck_item_carrinho_quantidade CHECK ((quantidade > 0))
);


--
-- Name: TABLE item_carrinho; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.item_carrinho IS 'Itens do carrinho (RF0031, RF0032) — não há reserva de estoque nesta fase';


--
-- Name: COLUMN item_carrinho.valor_unitario; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.item_carrinho.valor_unitario IS 'Fotografia do valor de venda do instrumento no momento em que foi adicionado ao carrinho';


--
-- Name: item_carrinho_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.item_carrinho_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: item_carrinho_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.item_carrinho_id_seq OWNED BY public.item_carrinho.id;


--
-- Name: item_estoque; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.item_estoque (
    id bigint NOT NULL,
    instrumento_id bigint NOT NULL,
    fornecedor_id bigint NOT NULL,
    quantidade integer NOT NULL,
    valor_custo numeric(12,2) NOT NULL,
    data_entrada date NOT NULL,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_item_estoque_custo CHECK ((valor_custo > (0)::numeric)),
    CONSTRAINT ck_item_estoque_quantidade CHECK ((quantidade > 0))
);


--
-- Name: TABLE item_estoque; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.item_estoque IS 'Histórico de lotes de entrada em estoque, por fornecedor e custo (RF0051, RN0050)';


--
-- Name: COLUMN item_estoque.valor_custo; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.item_estoque.valor_custo IS 'Custo unitário deste lote; o valor de venda do instrumento usa o maior custo entre todos os lotes (RN0051)';


--
-- Name: COLUMN item_estoque.data_entrada; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.item_estoque.data_entrada IS 'Obrigatória — nenhum item é registrado sem data de entrada (RNF0064)';


--
-- Name: item_estoque_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.item_estoque_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: item_estoque_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.item_estoque_id_seq OWNED BY public.item_estoque.id;


--
-- Name: item_pedido; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.item_pedido (
    id bigint NOT NULL,
    pedido_id bigint NOT NULL,
    instrumento_id bigint NOT NULL,
    instrumento_nome character varying(150) NOT NULL,
    quantidade integer NOT NULL,
    valor_unitario numeric(12,2) NOT NULL,
    em_troca boolean DEFAULT false NOT NULL,
    CONSTRAINT ck_item_pedido_quantidade CHECK ((quantidade > 0))
);


--
-- Name: TABLE item_pedido; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.item_pedido IS 'Itens do pedido, fotografados no momento da compra (RF0038)';


--
-- Name: COLUMN item_pedido.instrumento_nome; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.item_pedido.instrumento_nome IS 'Fotografia do nome do instrumento; preserva o histórico mesmo se o cadastro mudar depois';


--
-- Name: COLUMN item_pedido.em_troca; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.item_pedido.em_troca IS 'Reservado para o processo de troca (RF0041 em diante); sem uso nesta fatia';


--
-- Name: item_pedido_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.item_pedido_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: item_pedido_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.item_pedido_id_seq OWNED BY public.item_pedido.id;


--
-- Name: item_retirado; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.item_retirado (
    id bigint NOT NULL,
    carrinho_id bigint NOT NULL,
    instrumento_id bigint NOT NULL,
    quantidade integer NOT NULL,
    valor_unitario numeric(12,2) NOT NULL,
    retirado_em timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_item_retirado_quantidade CHECK ((quantidade > 0))
);


--
-- Name: TABLE item_retirado; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.item_retirado IS 'Itens removidos do carrinho por expiração do bloqueio, exibidos pela RNF0042';


--
-- Name: COLUMN item_retirado.valor_unitario; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.item_retirado.valor_unitario IS 'Preço no momento da adição; preservado para o cliente ver o que perdeu ao expirar';


--
-- Name: item_retirado_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.item_retirado_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: item_retirado_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.item_retirado_id_seq OWNED BY public.item_retirado.id;


--
-- Name: item_troca; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.item_troca (
    id bigint NOT NULL,
    troca_id bigint NOT NULL,
    item_pedido_id bigint NOT NULL,
    quantidade integer NOT NULL,
    CONSTRAINT ck_item_troca_quantidade CHECK ((quantidade > 0))
);


--
-- Name: TABLE item_troca; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.item_troca IS 'Itens da compra incluídos no pedido de troca (RF0041)';


--
-- Name: item_troca_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.item_troca_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: item_troca_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.item_troca_id_seq OWNED BY public.item_troca.id;


--
-- Name: log_transacao; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.log_transacao (
    id bigint NOT NULL,
    entidade character varying(60) NOT NULL,
    entidade_id character varying(40) NOT NULL,
    operacao character varying(12) NOT NULL,
    usuario_email character varying(150),
    dados_alterados jsonb NOT NULL,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_log_transacao_operacao CHECK (((operacao)::text = ANY ((ARRAY['INSERCAO'::character varying, 'ALTERACAO'::character varying])::text[])))
);


--
-- Name: TABLE log_transacao; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.log_transacao IS 'Auditoria de escrita do fluxo de vendas (RNF0012): quem, quando e o que mudou';


--
-- Name: COLUMN log_transacao.usuario_email; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.log_transacao.usuario_email IS 'Nulo apenas para escrita de sistema sem usuário autenticado no contexto (não deveria ocorrer neste fluxo)';


--
-- Name: COLUMN log_transacao.dados_alterados; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.log_transacao.dados_alterados IS 'Representação JSON dos campos alterados (ALTERACAO) ou do estado inicial (INSERCAO)';


--
-- Name: log_transacao_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.log_transacao_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: log_transacao_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.log_transacao_id_seq OWNED BY public.log_transacao.id;


--
-- Name: mensagem_chat; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mensagem_chat (
    id bigint NOT NULL,
    conversa_id bigint NOT NULL,
    autor character varying(12) NOT NULL,
    texto text NOT NULL,
    modelo_ia_id bigint,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_mensagem_chat_autor CHECK (((autor)::text = ANY ((ARRAY['CLIENTE'::character varying, 'ASSISTENTE'::character varying])::text[]))),
    CONSTRAINT ck_mensagem_chat_modelo CHECK ((((autor)::text = 'ASSISTENTE'::text) OR (modelo_ia_id IS NULL))),
    CONSTRAINT ck_mensagem_chat_texto CHECK (((length(texto) >= 1) AND (length(texto) <= 4000)))
);


--
-- Name: mensagem_chat_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.mensagem_chat_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: mensagem_chat_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.mensagem_chat_id_seq OWNED BY public.mensagem_chat.id;


--
-- Name: modelo_ia; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.modelo_ia (
    id bigint NOT NULL,
    versao integer NOT NULL,
    provedor character varying(30) NOT NULL,
    modelo_base character varying(100) NOT NULL,
    identificador character varying(300),
    job_id character varying(300),
    status character varying(20) NOT NULL,
    ativo boolean DEFAULT false NOT NULL,
    exemplos_total integer DEFAULT 0 NOT NULL,
    exemplos_vendas integer DEFAULT 0 NOT NULL,
    exemplos_feedback integer DEFAULT 0 NOT NULL,
    dados_ate timestamp with time zone NOT NULL,
    iniciado_em timestamp with time zone DEFAULT now() NOT NULL,
    concluido_em timestamp with time zone,
    erro character varying(1000),
    CONSTRAINT ck_modelo_ia_ativo_pronto CHECK (((NOT ativo) OR ((status)::text = 'PRONTO'::text))),
    CONSTRAINT ck_modelo_ia_status CHECK (((status)::text = ANY ((ARRAY['PREPARANDO'::character varying, 'TREINANDO'::character varying, 'PRONTO'::character varying, 'FALHOU'::character varying])::text[])))
);


--
-- Name: modelo_ia_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.modelo_ia_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: modelo_ia_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.modelo_ia_id_seq OWNED BY public.modelo_ia.id;


--
-- Name: notificacao; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notificacao (
    id bigint NOT NULL,
    cliente_id bigint NOT NULL,
    mensagem character varying(255) NOT NULL,
    lida boolean DEFAULT false NOT NULL,
    criado_em timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: TABLE notificacao; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.notificacao IS 'Notificações geradas ao cliente; nesta fase, a autorização de troca (RN0046)';


--
-- Name: notificacao_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.notificacao_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: notificacao_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.notificacao_id_seq OWNED BY public.notificacao.id;


--
-- Name: pagamento; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pagamento (
    id bigint NOT NULL,
    pedido_id bigint NOT NULL,
    cartao_id bigint,
    cupom_id bigint,
    valor numeric(12,2) NOT NULL,
    CONSTRAINT ck_pagamento_um_tipo CHECK ((((cartao_id IS NOT NULL) AND (cupom_id IS NULL)) OR ((cartao_id IS NULL) AND (cupom_id IS NOT NULL)))),
    CONSTRAINT ck_pagamento_valor_positivo CHECK ((valor > (0)::numeric))
);


--
-- Name: TABLE pagamento; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.pagamento IS 'Linhas de pagamento de um pedido — cartão (RF0036) ou cupom (RF0037), nunca os dois na mesma linha';


--
-- Name: COLUMN pagamento.valor; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pagamento.valor IS 'Piso de R$10 por linha de cartão é regra condicional (RN0034/RN0035), validada no service, não aqui';


--
-- Name: pagamento_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pagamento_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pagamento_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pagamento_id_seq OWNED BY public.pagamento.id;


--
-- Name: pedido; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pedido (
    id bigint NOT NULL,
    numero character varying(20) NOT NULL,
    cliente_id bigint NOT NULL,
    endereco_entrega_id bigint NOT NULL,
    status character varying(20) NOT NULL,
    valor_frete numeric(12,2) NOT NULL,
    valor_total numeric(12,2) NOT NULL,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_pedido_status CHECK (((status)::text = ANY ((ARRAY['EM_PROCESSAMENTO'::character varying, 'APROVADA'::character varying, 'REPROVADA'::character varying, 'EM_TRANSPORTE'::character varying, 'ENTREGUE'::character varying, 'EM_TROCA'::character varying, 'TROCA_AUTORIZADA'::character varying, 'TROCADO'::character varying])::text[]))),
    CONSTRAINT ck_pedido_valor_frete_nao_negativo CHECK ((valor_frete >= (0)::numeric)),
    CONSTRAINT ck_pedido_valor_total_nao_negativo CHECK ((valor_total >= (0)::numeric))
);


--
-- Name: TABLE pedido; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.pedido IS 'Pedido de compra e seu ciclo de vida de status (RF0038)';


--
-- Name: COLUMN pedido.numero; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pedido.numero IS 'Número único no formato PED-00001';


--
-- Name: COLUMN pedido.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.pedido.status IS 'Ciclo de vida completo do DRS; esta fatia só grava EM_PROCESSAMENTO — RN0037/RN0038 (aprovação) fora de escopo';


--
-- Name: pedido_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pedido_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pedido_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pedido_id_seq OWNED BY public.pedido.id;


--
-- Name: preferencia_cliente; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.preferencia_cliente (
    id bigint NOT NULL,
    cliente_id bigint NOT NULL,
    nivel character varying(20) NOT NULL,
    orcamento_maximo numeric(12,2),
    observacoes character varying(300),
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    atualizado_em timestamp with time zone,
    CONSTRAINT ck_preferencia_cliente_nivel CHECK (((nivel)::text = ANY ((ARRAY['INICIANTE'::character varying, 'INTERMEDIARIO'::character varying, 'AVANCADO'::character varying])::text[]))),
    CONSTRAINT ck_preferencia_cliente_orcamento CHECK (((orcamento_maximo IS NULL) OR (orcamento_maximo > (0)::numeric)))
);


--
-- Name: preferencia_cliente_categoria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.preferencia_cliente_categoria (
    preferencia_id bigint NOT NULL,
    categoria_id bigint NOT NULL
);


--
-- Name: preferencia_cliente_estilo; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.preferencia_cliente_estilo (
    preferencia_id bigint NOT NULL,
    estilo character varying(20) NOT NULL,
    CONSTRAINT ck_preferencia_cliente_estilo CHECK (((estilo)::text = ANY ((ARRAY['ROCK'::character varying, 'BLUES'::character varying, 'METAL'::character varying, 'JAZZ'::character varying, 'POP'::character varying, 'MPB'::character varying, 'FUNK'::character varying, 'SERTANEJO'::character varying, 'GOSPEL'::character varying, 'ELETRONICA'::character varying, 'CLASSICA'::character varying])::text[])))
);


--
-- Name: preferencia_cliente_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.preferencia_cliente_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: preferencia_cliente_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.preferencia_cliente_id_seq OWNED BY public.preferencia_cliente.id;


--
-- Name: seq_codigo_cliente; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_codigo_cliente
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_codigo_cupom; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_codigo_cupom
    START WITH 1000
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: SEQUENCE seq_codigo_cupom; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON SEQUENCE public.seq_codigo_cupom IS 'Numeração dos cupons de troco emitidos pelo troco de pagamento (RN0036)';


--
-- Name: seq_codigo_instrumento; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_codigo_instrumento
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_numero_pedido; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_numero_pedido
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: seq_numero_troca; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_numero_troca
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: SEQUENCE seq_numero_troca; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON SEQUENCE public.seq_numero_troca IS 'Numeração dos pedidos de troca, no formato TRC-00001';


--
-- Name: troca; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.troca (
    id bigint NOT NULL,
    numero character varying(20) NOT NULL,
    pedido_id bigint NOT NULL,
    cliente_id bigint NOT NULL,
    status character varying(20) NOT NULL,
    valor numeric(12,2) NOT NULL,
    retorna_estoque boolean,
    cupom_id bigint,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    atualizado_em timestamp with time zone,
    motivo_negativa character varying(180),
    CONSTRAINT ck_troca_conclusao CHECK ((((status)::text <> 'TROCADO'::text) OR ((retorna_estoque IS NOT NULL) AND (cupom_id IS NOT NULL)))),
    CONSTRAINT ck_troca_negativa CHECK (((((status)::text = 'TROCA_NEGADA'::text) AND (motivo_negativa IS NOT NULL) AND (btrim((motivo_negativa)::text) <> ''::text)) OR (((status)::text <> 'TROCA_NEGADA'::text) AND (motivo_negativa IS NULL)))),
    CONSTRAINT ck_troca_status CHECK (((status)::text = ANY ((ARRAY['EM_TROCA'::character varying, 'TROCA_AUTORIZADA'::character varying, 'TROCADO'::character varying, 'TROCA_NEGADA'::character varying])::text[]))),
    CONSTRAINT ck_troca_valor CHECK ((valor > (0)::numeric))
);


--
-- Name: TABLE troca; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.troca IS 'Pedido de troca de itens de uma compra entregue (RF0041, RN0041)';


--
-- Name: COLUMN troca.valor; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.troca.valor IS 'Soma dos itens trocados; vira o valor do cupom de troca (RF0045)';


--
-- Name: COLUMN troca.retorna_estoque; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.troca.retorna_estoque IS 'Decisão do administrador na confirmação de recebimento (RF0044); nulo até lá';


--
-- Name: COLUMN troca.cupom_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.troca.cupom_id IS 'Cupom de troca emitido ao concluir (RF0045); nulo até lá';


--
-- Name: COLUMN troca.motivo_negativa; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.troca.motivo_negativa IS 'Motivo informado pelo administrador ao negar a troca; nulo nos demais estados';


--
-- Name: troca_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.troca_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: troca_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.troca_id_seq OWNED BY public.troca.id;


--
-- Name: usuario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario (
    id bigint NOT NULL,
    email character varying(150) NOT NULL,
    senha character varying(60) NOT NULL,
    papel character varying(20) NOT NULL,
    ativo boolean DEFAULT true NOT NULL,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    atualizado_em timestamp with time zone,
    CONSTRAINT ck_usuario_papel CHECK (((papel)::text = ANY ((ARRAY['CLIENTE'::character varying, 'ADMINISTRADOR'::character varying, 'GERENTE_VENDAS'::character varying])::text[])))
);


--
-- Name: TABLE usuario; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.usuario IS 'Credenciais e perfil de acesso (RNF0033)';


--
-- Name: COLUMN usuario.email; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.usuario.email IS 'Identificador de login. Gravado sempre em minúsculas pelo service';


--
-- Name: COLUMN usuario.senha; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.usuario.senha IS 'Hash BCrypt, sempre 60 caracteres (RNF0033)';


--
-- Name: COLUMN usuario.ativo; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.usuario.ativo IS 'FALSE = cadastro inativado; o registro nunca é excluído (RF0023)';


--
-- Name: usuario_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.usuario_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: usuario_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.usuario_id_seq OWNED BY public.usuario.id;


--
-- Name: autorizacao_preco id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.autorizacao_preco ALTER COLUMN id SET DEFAULT nextval('public.autorizacao_preco_id_seq'::regclass);


--
-- Name: bandeira id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bandeira ALTER COLUMN id SET DEFAULT nextval('public.bandeira_id_seq'::regclass);


--
-- Name: carrinho id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carrinho ALTER COLUMN id SET DEFAULT nextval('public.carrinho_id_seq'::regclass);


--
-- Name: cartao id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cartao ALTER COLUMN id SET DEFAULT nextval('public.cartao_id_seq'::regclass);


--
-- Name: categoria id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categoria ALTER COLUMN id SET DEFAULT nextval('public.categoria_id_seq'::regclass);


--
-- Name: cliente id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cliente ALTER COLUMN id SET DEFAULT nextval('public.cliente_id_seq'::regclass);


--
-- Name: conversa_chat id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversa_chat ALTER COLUMN id SET DEFAULT nextval('public.conversa_chat_id_seq'::regclass);


--
-- Name: cupom id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cupom ALTER COLUMN id SET DEFAULT nextval('public.cupom_id_seq'::regclass);


--
-- Name: endereco id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.endereco ALTER COLUMN id SET DEFAULT nextval('public.endereco_id_seq'::regclass);


--
-- Name: fabricante id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fabricante ALTER COLUMN id SET DEFAULT nextval('public.fabricante_id_seq'::regclass);


--
-- Name: feedback_resposta id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feedback_resposta ALTER COLUMN id SET DEFAULT nextval('public.feedback_resposta_id_seq'::regclass);


--
-- Name: fornecedor id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fornecedor ALTER COLUMN id SET DEFAULT nextval('public.fornecedor_id_seq'::regclass);


--
-- Name: grupo_precificacao id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grupo_precificacao ALTER COLUMN id SET DEFAULT nextval('public.grupo_precificacao_id_seq'::regclass);


--
-- Name: historico_status_instrumento id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historico_status_instrumento ALTER COLUMN id SET DEFAULT nextval('public.historico_status_instrumento_id_seq'::regclass);


--
-- Name: instrumento id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.instrumento ALTER COLUMN id SET DEFAULT nextval('public.instrumento_id_seq'::regclass);


--
-- Name: item_carrinho id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_carrinho ALTER COLUMN id SET DEFAULT nextval('public.item_carrinho_id_seq'::regclass);


--
-- Name: item_estoque id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_estoque ALTER COLUMN id SET DEFAULT nextval('public.item_estoque_id_seq'::regclass);


--
-- Name: item_pedido id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_pedido ALTER COLUMN id SET DEFAULT nextval('public.item_pedido_id_seq'::regclass);


--
-- Name: item_retirado id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_retirado ALTER COLUMN id SET DEFAULT nextval('public.item_retirado_id_seq'::regclass);


--
-- Name: item_troca id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_troca ALTER COLUMN id SET DEFAULT nextval('public.item_troca_id_seq'::regclass);


--
-- Name: log_transacao id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_transacao ALTER COLUMN id SET DEFAULT nextval('public.log_transacao_id_seq'::regclass);


--
-- Name: mensagem_chat id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mensagem_chat ALTER COLUMN id SET DEFAULT nextval('public.mensagem_chat_id_seq'::regclass);


--
-- Name: modelo_ia id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.modelo_ia ALTER COLUMN id SET DEFAULT nextval('public.modelo_ia_id_seq'::regclass);


--
-- Name: notificacao id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificacao ALTER COLUMN id SET DEFAULT nextval('public.notificacao_id_seq'::regclass);


--
-- Name: pagamento id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pagamento ALTER COLUMN id SET DEFAULT nextval('public.pagamento_id_seq'::regclass);


--
-- Name: pedido id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido ALTER COLUMN id SET DEFAULT nextval('public.pedido_id_seq'::regclass);


--
-- Name: preferencia_cliente id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.preferencia_cliente ALTER COLUMN id SET DEFAULT nextval('public.preferencia_cliente_id_seq'::regclass);


--
-- Name: troca id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.troca ALTER COLUMN id SET DEFAULT nextval('public.troca_id_seq'::regclass);


--
-- Name: usuario id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario ALTER COLUMN id SET DEFAULT nextval('public.usuario_id_seq'::regclass);


--
-- Name: flyway_schema_history flyway_schema_history_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flyway_schema_history
    ADD CONSTRAINT flyway_schema_history_pk PRIMARY KEY (installed_rank);


--
-- Name: autorizacao_preco pk_autorizacao_preco; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.autorizacao_preco
    ADD CONSTRAINT pk_autorizacao_preco PRIMARY KEY (id);


--
-- Name: bandeira pk_bandeira; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bandeira
    ADD CONSTRAINT pk_bandeira PRIMARY KEY (id);


--
-- Name: carrinho pk_carrinho; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carrinho
    ADD CONSTRAINT pk_carrinho PRIMARY KEY (id);


--
-- Name: cartao pk_cartao; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cartao
    ADD CONSTRAINT pk_cartao PRIMARY KEY (id);


--
-- Name: categoria pk_categoria; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categoria
    ADD CONSTRAINT pk_categoria PRIMARY KEY (id);


--
-- Name: cliente pk_cliente; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cliente
    ADD CONSTRAINT pk_cliente PRIMARY KEY (id);


--
-- Name: conversa_chat pk_conversa_chat; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversa_chat
    ADD CONSTRAINT pk_conversa_chat PRIMARY KEY (id);


--
-- Name: cupom pk_cupom; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cupom
    ADD CONSTRAINT pk_cupom PRIMARY KEY (id);


--
-- Name: endereco pk_endereco; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.endereco
    ADD CONSTRAINT pk_endereco PRIMARY KEY (id);


--
-- Name: fabricante pk_fabricante; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fabricante
    ADD CONSTRAINT pk_fabricante PRIMARY KEY (id);


--
-- Name: feedback_resposta pk_feedback_resposta; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feedback_resposta
    ADD CONSTRAINT pk_feedback_resposta PRIMARY KEY (id);


--
-- Name: fornecedor pk_fornecedor; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fornecedor
    ADD CONSTRAINT pk_fornecedor PRIMARY KEY (id);


--
-- Name: grupo_precificacao pk_grupo_precificacao; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grupo_precificacao
    ADD CONSTRAINT pk_grupo_precificacao PRIMARY KEY (id);


--
-- Name: historico_status_instrumento pk_historico_status_instrumento; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historico_status_instrumento
    ADD CONSTRAINT pk_historico_status_instrumento PRIMARY KEY (id);


--
-- Name: instrumento pk_instrumento; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.instrumento
    ADD CONSTRAINT pk_instrumento PRIMARY KEY (id);


--
-- Name: instrumento_categoria pk_instrumento_categoria; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.instrumento_categoria
    ADD CONSTRAINT pk_instrumento_categoria PRIMARY KEY (instrumento_id, categoria_id);


--
-- Name: item_carrinho pk_item_carrinho; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_carrinho
    ADD CONSTRAINT pk_item_carrinho PRIMARY KEY (id);


--
-- Name: item_estoque pk_item_estoque; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_estoque
    ADD CONSTRAINT pk_item_estoque PRIMARY KEY (id);


--
-- Name: item_pedido pk_item_pedido; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_pedido
    ADD CONSTRAINT pk_item_pedido PRIMARY KEY (id);


--
-- Name: item_retirado pk_item_retirado; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_retirado
    ADD CONSTRAINT pk_item_retirado PRIMARY KEY (id);


--
-- Name: item_troca pk_item_troca; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_troca
    ADD CONSTRAINT pk_item_troca PRIMARY KEY (id);


--
-- Name: log_transacao pk_log_transacao; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_transacao
    ADD CONSTRAINT pk_log_transacao PRIMARY KEY (id);


--
-- Name: mensagem_chat pk_mensagem_chat; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mensagem_chat
    ADD CONSTRAINT pk_mensagem_chat PRIMARY KEY (id);


--
-- Name: modelo_ia pk_modelo_ia; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.modelo_ia
    ADD CONSTRAINT pk_modelo_ia PRIMARY KEY (id);


--
-- Name: notificacao pk_notificacao; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificacao
    ADD CONSTRAINT pk_notificacao PRIMARY KEY (id);


--
-- Name: pagamento pk_pagamento; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pagamento
    ADD CONSTRAINT pk_pagamento PRIMARY KEY (id);


--
-- Name: pedido pk_pedido; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido
    ADD CONSTRAINT pk_pedido PRIMARY KEY (id);


--
-- Name: preferencia_cliente pk_preferencia_cliente; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.preferencia_cliente
    ADD CONSTRAINT pk_preferencia_cliente PRIMARY KEY (id);


--
-- Name: preferencia_cliente_categoria pk_preferencia_cliente_categoria; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.preferencia_cliente_categoria
    ADD CONSTRAINT pk_preferencia_cliente_categoria PRIMARY KEY (preferencia_id, categoria_id);


--
-- Name: preferencia_cliente_estilo pk_preferencia_cliente_estilo; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.preferencia_cliente_estilo
    ADD CONSTRAINT pk_preferencia_cliente_estilo PRIMARY KEY (preferencia_id, estilo);


--
-- Name: troca pk_troca; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.troca
    ADD CONSTRAINT pk_troca PRIMARY KEY (id);


--
-- Name: usuario pk_usuario; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT pk_usuario PRIMARY KEY (id);


--
-- Name: bandeira uk_bandeira_nome; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bandeira
    ADD CONSTRAINT uk_bandeira_nome UNIQUE (nome);


--
-- Name: carrinho uk_carrinho_cliente; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carrinho
    ADD CONSTRAINT uk_carrinho_cliente UNIQUE (cliente_id);


--
-- Name: categoria uk_categoria_nome; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categoria
    ADD CONSTRAINT uk_categoria_nome UNIQUE (nome);


--
-- Name: cliente uk_cliente_codigo; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cliente
    ADD CONSTRAINT uk_cliente_codigo UNIQUE (codigo);


--
-- Name: cliente uk_cliente_cpf; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cliente
    ADD CONSTRAINT uk_cliente_cpf UNIQUE (cpf);


--
-- Name: cliente uk_cliente_usuario; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cliente
    ADD CONSTRAINT uk_cliente_usuario UNIQUE (usuario_id);


--
-- Name: cupom uk_cupom_codigo; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cupom
    ADD CONSTRAINT uk_cupom_codigo UNIQUE (codigo);


--
-- Name: fabricante uk_fabricante_nome; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fabricante
    ADD CONSTRAINT uk_fabricante_nome UNIQUE (nome);


--
-- Name: feedback_resposta uk_feedback_resposta_mensagem; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feedback_resposta
    ADD CONSTRAINT uk_feedback_resposta_mensagem UNIQUE (mensagem_id);


--
-- Name: fornecedor uk_fornecedor_nome; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fornecedor
    ADD CONSTRAINT uk_fornecedor_nome UNIQUE (nome);


--
-- Name: grupo_precificacao uk_grupo_precificacao_nome; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grupo_precificacao
    ADD CONSTRAINT uk_grupo_precificacao_nome UNIQUE (nome);


--
-- Name: instrumento uk_instrumento_codigo; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.instrumento
    ADD CONSTRAINT uk_instrumento_codigo UNIQUE (codigo);


--
-- Name: instrumento uk_instrumento_codigo_barras; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.instrumento
    ADD CONSTRAINT uk_instrumento_codigo_barras UNIQUE (codigo_barras);


--
-- Name: modelo_ia uk_modelo_ia_versao; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.modelo_ia
    ADD CONSTRAINT uk_modelo_ia_versao UNIQUE (versao);


--
-- Name: pedido uk_pedido_numero; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido
    ADD CONSTRAINT uk_pedido_numero UNIQUE (numero);


--
-- Name: preferencia_cliente uk_preferencia_cliente_cliente; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.preferencia_cliente
    ADD CONSTRAINT uk_preferencia_cliente_cliente UNIQUE (cliente_id);


--
-- Name: troca uk_troca_numero; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.troca
    ADD CONSTRAINT uk_troca_numero UNIQUE (numero);


--
-- Name: usuario uk_usuario_email; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT uk_usuario_email UNIQUE (email);


--
-- Name: flyway_schema_history_s_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX flyway_schema_history_s_idx ON public.flyway_schema_history USING btree (success);


--
-- Name: ix_autorizacao_preco_instrumento; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_autorizacao_preco_instrumento ON public.autorizacao_preco USING btree (instrumento_id);


--
-- Name: ix_cartao_cliente; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_cartao_cliente ON public.cartao USING btree (cliente_id);


--
-- Name: ix_cliente_nome; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_cliente_nome ON public.cliente USING btree (lower((nome)::text));


--
-- Name: ix_conversa_chat_cliente; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_conversa_chat_cliente ON public.conversa_chat USING btree (cliente_id, iniciada_em);


--
-- Name: ix_cupom_cliente; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_cupom_cliente ON public.cupom USING btree (cliente_id);


--
-- Name: ix_endereco_cliente; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_endereco_cliente ON public.endereco USING btree (cliente_id);


--
-- Name: ix_feedback_resposta_data; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_feedback_resposta_data ON public.feedback_resposta USING btree (COALESCE(atualizado_em, criado_em));


--
-- Name: ix_historico_status_instrumento; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_historico_status_instrumento ON public.historico_status_instrumento USING btree (instrumento_id, criado_em DESC);


--
-- Name: ix_instrumento_categoria_categoria; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_instrumento_categoria_categoria ON public.instrumento_categoria USING btree (categoria_id);


--
-- Name: ix_instrumento_nome; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_instrumento_nome ON public.instrumento USING btree (lower((nome)::text));


--
-- Name: ix_item_estoque_instrumento; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_item_estoque_instrumento ON public.item_estoque USING btree (instrumento_id);


--
-- Name: ix_item_pedido_instrumento; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_item_pedido_instrumento ON public.item_pedido USING btree (instrumento_id);


--
-- Name: ix_item_pedido_pedido; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_item_pedido_pedido ON public.item_pedido USING btree (pedido_id);


--
-- Name: ix_item_retirado_carrinho; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_item_retirado_carrinho ON public.item_retirado USING btree (carrinho_id);


--
-- Name: ix_item_troca_troca; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_item_troca_troca ON public.item_troca USING btree (troca_id);


--
-- Name: ix_log_transacao_entidade; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_log_transacao_entidade ON public.log_transacao USING btree (entidade, entidade_id);


--
-- Name: ix_mensagem_chat_conversa; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_mensagem_chat_conversa ON public.mensagem_chat USING btree (conversa_id, criado_em);


--
-- Name: ix_notificacao_cliente; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_notificacao_cliente ON public.notificacao USING btree (cliente_id, lida);


--
-- Name: ix_pagamento_pedido; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pagamento_pedido ON public.pagamento USING btree (pedido_id);


--
-- Name: ix_pedido_cliente; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pedido_cliente ON public.pedido USING btree (cliente_id);


--
-- Name: ix_pedido_status_criado_em; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pedido_status_criado_em ON public.pedido USING btree (status, criado_em);


--
-- Name: ix_troca_cliente; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_troca_cliente ON public.troca USING btree (cliente_id);


--
-- Name: ix_troca_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_troca_status ON public.troca USING btree (status);


--
-- Name: ux_cartao_preferencial; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ux_cartao_preferencial ON public.cartao USING btree (cliente_id) WHERE preferencial;


--
-- Name: ux_endereco_principal; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ux_endereco_principal ON public.endereco USING btree (cliente_id) WHERE principal;


--
-- Name: ux_item_carrinho_instrumento; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ux_item_carrinho_instrumento ON public.item_carrinho USING btree (carrinho_id, instrumento_id);


--
-- Name: ux_item_troca_item; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ux_item_troca_item ON public.item_troca USING btree (troca_id, item_pedido_id);


--
-- Name: ux_modelo_ia_ativo; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ux_modelo_ia_ativo ON public.modelo_ia USING btree (ativo) WHERE ativo;


--
-- Name: autorizacao_preco fk_autorizacao_preco_instrumento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.autorizacao_preco
    ADD CONSTRAINT fk_autorizacao_preco_instrumento FOREIGN KEY (instrumento_id) REFERENCES public.instrumento(id);


--
-- Name: carrinho fk_carrinho_cliente; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carrinho
    ADD CONSTRAINT fk_carrinho_cliente FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: cartao fk_cartao_bandeira; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cartao
    ADD CONSTRAINT fk_cartao_bandeira FOREIGN KEY (bandeira_id) REFERENCES public.bandeira(id);


--
-- Name: cartao fk_cartao_cliente; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cartao
    ADD CONSTRAINT fk_cartao_cliente FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: cliente fk_cliente_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cliente
    ADD CONSTRAINT fk_cliente_usuario FOREIGN KEY (usuario_id) REFERENCES public.usuario(id);


--
-- Name: conversa_chat fk_conversa_chat_cliente; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversa_chat
    ADD CONSTRAINT fk_conversa_chat_cliente FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: cupom fk_cupom_cliente; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cupom
    ADD CONSTRAINT fk_cupom_cliente FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: cupom fk_cupom_pedido_utilizacao; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cupom
    ADD CONSTRAINT fk_cupom_pedido_utilizacao FOREIGN KEY (pedido_utilizacao_id) REFERENCES public.pedido(id);


--
-- Name: endereco fk_endereco_cliente; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.endereco
    ADD CONSTRAINT fk_endereco_cliente FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: feedback_resposta fk_feedback_resposta_cliente; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feedback_resposta
    ADD CONSTRAINT fk_feedback_resposta_cliente FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: feedback_resposta fk_feedback_resposta_mensagem; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feedback_resposta
    ADD CONSTRAINT fk_feedback_resposta_mensagem FOREIGN KEY (mensagem_id) REFERENCES public.mensagem_chat(id);


--
-- Name: historico_status_instrumento fk_historico_status_instrumento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historico_status_instrumento
    ADD CONSTRAINT fk_historico_status_instrumento FOREIGN KEY (instrumento_id) REFERENCES public.instrumento(id);


--
-- Name: instrumento_categoria fk_instrumento_categoria_categoria; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.instrumento_categoria
    ADD CONSTRAINT fk_instrumento_categoria_categoria FOREIGN KEY (categoria_id) REFERENCES public.categoria(id);


--
-- Name: instrumento_categoria fk_instrumento_categoria_instrumento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.instrumento_categoria
    ADD CONSTRAINT fk_instrumento_categoria_instrumento FOREIGN KEY (instrumento_id) REFERENCES public.instrumento(id);


--
-- Name: instrumento fk_instrumento_fabricante; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.instrumento
    ADD CONSTRAINT fk_instrumento_fabricante FOREIGN KEY (fabricante_id) REFERENCES public.fabricante(id);


--
-- Name: instrumento fk_instrumento_grupo_preco; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.instrumento
    ADD CONSTRAINT fk_instrumento_grupo_preco FOREIGN KEY (grupo_precificacao_id) REFERENCES public.grupo_precificacao(id);


--
-- Name: item_carrinho fk_item_carrinho_carrinho; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_carrinho
    ADD CONSTRAINT fk_item_carrinho_carrinho FOREIGN KEY (carrinho_id) REFERENCES public.carrinho(id);


--
-- Name: item_carrinho fk_item_carrinho_instrumento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_carrinho
    ADD CONSTRAINT fk_item_carrinho_instrumento FOREIGN KEY (instrumento_id) REFERENCES public.instrumento(id);


--
-- Name: item_estoque fk_item_estoque_fornecedor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_estoque
    ADD CONSTRAINT fk_item_estoque_fornecedor FOREIGN KEY (fornecedor_id) REFERENCES public.fornecedor(id);


--
-- Name: item_estoque fk_item_estoque_instrumento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_estoque
    ADD CONSTRAINT fk_item_estoque_instrumento FOREIGN KEY (instrumento_id) REFERENCES public.instrumento(id);


--
-- Name: item_pedido fk_item_pedido_instrumento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_pedido
    ADD CONSTRAINT fk_item_pedido_instrumento FOREIGN KEY (instrumento_id) REFERENCES public.instrumento(id);


--
-- Name: item_pedido fk_item_pedido_pedido; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_pedido
    ADD CONSTRAINT fk_item_pedido_pedido FOREIGN KEY (pedido_id) REFERENCES public.pedido(id);


--
-- Name: item_retirado fk_item_retirado_carrinho; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_retirado
    ADD CONSTRAINT fk_item_retirado_carrinho FOREIGN KEY (carrinho_id) REFERENCES public.carrinho(id);


--
-- Name: item_retirado fk_item_retirado_instrumento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_retirado
    ADD CONSTRAINT fk_item_retirado_instrumento FOREIGN KEY (instrumento_id) REFERENCES public.instrumento(id);


--
-- Name: item_troca fk_item_troca_item_pedido; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_troca
    ADD CONSTRAINT fk_item_troca_item_pedido FOREIGN KEY (item_pedido_id) REFERENCES public.item_pedido(id);


--
-- Name: item_troca fk_item_troca_troca; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_troca
    ADD CONSTRAINT fk_item_troca_troca FOREIGN KEY (troca_id) REFERENCES public.troca(id);


--
-- Name: mensagem_chat fk_mensagem_chat_conversa; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mensagem_chat
    ADD CONSTRAINT fk_mensagem_chat_conversa FOREIGN KEY (conversa_id) REFERENCES public.conversa_chat(id);


--
-- Name: mensagem_chat fk_mensagem_chat_modelo_ia; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mensagem_chat
    ADD CONSTRAINT fk_mensagem_chat_modelo_ia FOREIGN KEY (modelo_ia_id) REFERENCES public.modelo_ia(id);


--
-- Name: notificacao fk_notificacao_cliente; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificacao
    ADD CONSTRAINT fk_notificacao_cliente FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: pagamento fk_pagamento_cartao; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pagamento
    ADD CONSTRAINT fk_pagamento_cartao FOREIGN KEY (cartao_id) REFERENCES public.cartao(id);


--
-- Name: pagamento fk_pagamento_cupom; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pagamento
    ADD CONSTRAINT fk_pagamento_cupom FOREIGN KEY (cupom_id) REFERENCES public.cupom(id);


--
-- Name: pagamento fk_pagamento_pedido; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pagamento
    ADD CONSTRAINT fk_pagamento_pedido FOREIGN KEY (pedido_id) REFERENCES public.pedido(id);


--
-- Name: pedido fk_pedido_cliente; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido
    ADD CONSTRAINT fk_pedido_cliente FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: pedido fk_pedido_endereco_entrega; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido
    ADD CONSTRAINT fk_pedido_endereco_entrega FOREIGN KEY (endereco_entrega_id) REFERENCES public.endereco(id);


--
-- Name: preferencia_cliente_categoria fk_preferencia_cliente_categoria_categoria; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.preferencia_cliente_categoria
    ADD CONSTRAINT fk_preferencia_cliente_categoria_categoria FOREIGN KEY (categoria_id) REFERENCES public.categoria(id);


--
-- Name: preferencia_cliente_categoria fk_preferencia_cliente_categoria_preferencia; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.preferencia_cliente_categoria
    ADD CONSTRAINT fk_preferencia_cliente_categoria_preferencia FOREIGN KEY (preferencia_id) REFERENCES public.preferencia_cliente(id) ON DELETE CASCADE;


--
-- Name: preferencia_cliente fk_preferencia_cliente_cliente; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.preferencia_cliente
    ADD CONSTRAINT fk_preferencia_cliente_cliente FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: preferencia_cliente_estilo fk_preferencia_cliente_estilo_preferencia; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.preferencia_cliente_estilo
    ADD CONSTRAINT fk_preferencia_cliente_estilo_preferencia FOREIGN KEY (preferencia_id) REFERENCES public.preferencia_cliente(id) ON DELETE CASCADE;


--
-- Name: troca fk_troca_cliente; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.troca
    ADD CONSTRAINT fk_troca_cliente FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: troca fk_troca_cupom; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.troca
    ADD CONSTRAINT fk_troca_cupom FOREIGN KEY (cupom_id) REFERENCES public.cupom(id);


--
-- Name: troca fk_troca_pedido; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.troca
    ADD CONSTRAINT fk_troca_pedido FOREIGN KEY (pedido_id) REFERENCES public.pedido(id);


--
-- PostgreSQL database dump complete
--


