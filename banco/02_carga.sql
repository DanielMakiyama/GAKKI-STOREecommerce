-- =====================================================================
-- GAKKI STORE — 02_carga.sql
-- Script de CARGA com os dados da apresentação. Rodar DEPOIS do
-- 01_criacao.sql, no mesmo banco.
--
-- Conteúdo (o mesmo das migrations de seed V999, V1000, V1001, V1002 e V1003):
--   * 1 administrador, 1 gerente de vendas e 8 clientes, com endereços e cartões
--       admin@gakkistore.com   / Admin@2026
--       cliente@gakkistore.com / Cliente@2026   (Cliente Demonstração)
--       gerente@gakkistore.com / Gerente@2026   (gerente de vendas, RN0014)
--       demais clientes        / Senha@2026
--     Senhas gravadas só como hash BCrypt (RNF0033).
--   * 36 instrumentos em 8 categorias, com estoque, preço e os dados
--     obrigatórios da RN0011; INST-0035 é candidato à inativação
--     automática (RF0013) e INST-0036 está inativo, com histórico (RN0015)
--   * 4 cupons do Cliente Demonstração: TROCA-0001 R$ 20, TROCA-0002 R$ 40,
--     TROCA-0003 R$ 35 e PROMO-0001 R$ 45
--   * 85 pedidos, de jan/2025 a nov/2026, que alimentam o gráfico de
--     análise — inclusive o período 10/11/2025 a 15/03/2026 do roteiro
--   * preferências, conversas e avaliações do chatbot (RNF0044)
--   * o histórico do Flyway (flyway_schema_history)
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

--
-- Data for Name: fabricante; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.fabricante (id, nome) VALUES (1, 'Fender');
INSERT INTO public.fabricante (id, nome) VALUES (2, 'Yamaha');
INSERT INTO public.fabricante (id, nome) VALUES (3, 'Boss');
INSERT INTO public.fabricante (id, nome) VALUES (4, 'Focusrite');
INSERT INTO public.fabricante (id, nome) VALUES (5, 'Elixir');
INSERT INTO public.fabricante (id, nome) VALUES (6, 'Squier');
INSERT INTO public.fabricante (id, nome) VALUES (7, 'Ibanez');
INSERT INTO public.fabricante (id, nome) VALUES (8, 'Epiphone');
INSERT INTO public.fabricante (id, nome) VALUES (9, 'Gibson');
INSERT INTO public.fabricante (id, nome) VALUES (10, 'Takamine');
INSERT INTO public.fabricante (id, nome) VALUES (11, 'Ampeg');
INSERT INTO public.fabricante (id, nome) VALUES (12, 'Casio');
INSERT INTO public.fabricante (id, nome) VALUES (13, 'Roland');
INSERT INTO public.fabricante (id, nome) VALUES (14, 'Arturia');
INSERT INTO public.fabricante (id, nome) VALUES (15, 'Behringer');
INSERT INTO public.fabricante (id, nome) VALUES (16, 'Audio-Technica');
INSERT INTO public.fabricante (id, nome) VALUES (17, 'Santo Angelo');
INSERT INTO public.fabricante (id, nome) VALUES (18, 'Dunlop');
INSERT INTO public.fabricante (id, nome) VALUES (19, 'Snark');
INSERT INTO public.fabricante (id, nome) VALUES (20, 'D''Addario');


--
-- Data for Name: grupo_precificacao; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.grupo_precificacao (id, nome, margem_percentual, ativo) VALUES (1, 'Padrão 40%', 40.00, true);
INSERT INTO public.grupo_precificacao (id, nome, margem_percentual, ativo) VALUES (2, 'Premium 30%', 30.00, true);
INSERT INTO public.grupo_precificacao (id, nome, margem_percentual, ativo) VALUES (3, 'Acessórios 60%', 60.00, true);


--
-- Data for Name: instrumento; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (1, 'INST-0001', 'Guitarra Fender Player Stratocaster', 'Corpo em alder, braço em maple, três captadores single-coil. Acompanha bag.', 1, 1, 2024, 1400.00, 5, true, '2026-12-02 13:29:18.710368-03', '7890000000001', 3.60, 100.0, 35.0, 6.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (2, 'INST-0002', 'Teclado Yamaha MX61', 'Sintetizador de 61 teclas sensíveis ao toque, com banco de sons Motif XS.', 2, 1, 2023, 2800.00, 3, true, '2026-12-02 13:29:18.710368-03', '7890000000002', 5.00, 12.0, 95.0, 30.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (3, 'INST-0003', 'Pedal Boss DS-1 Distortion', 'Pedal de distorção clássico, controles de tom, nível e distorção.', 3, 1, 2025, 700.00, 8, true, '2026-12-02 13:29:18.710368-03', '7890000000003', 0.40, 5.9, 12.9, 7.3);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (4, 'INST-0004', 'Interface Focusrite Scarlett 2i2', 'Interface de áudio USB de duas entradas, pré-amplificadores Scarlett.', 4, 1, 2025, 1260.00, 2, true, '2026-12-02 13:29:18.710368-03', '7890000000004', 0.50, 5.0, 18.0, 11.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (5, 'INST-0005', 'Jogo de Cordas Elixir Nanoweb .010', 'Encordoamento para guitarra, calibre .010-.046, revestimento Nanoweb.', 5, 1, 2026, 35.00, 50, true, '2026-12-02 13:29:18.710368-03', '7890000000005', 0.06, 12.0, 12.0, 1.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (6, 'INST-0006', 'Guitarra Fender Telecaster Vintage II', 'Edição limitada, corpo em pine, captadores vintage. Sem previsão de reposição.', 1, 1, 2025, 1680.00, 0, true, '2026-12-02 13:29:18.710368-03', '7890000000006', 3.60, 100.0, 35.0, 6.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (7, 'INST-0016', 'Amplificador Fender Frontman 20G', 'Amplificador de guitarra de 20 W com canal limpo e drive. Compacto, indicado para estudo em casa e para iniciantes.', 1, 1, 2024, 630.00, 6, true, '2026-12-02 13:29:18.887778-03', '7890000000016', 11.00, 40.0, 38.0, 22.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (8, 'INST-0021', 'Piano Digital Yamaha P-45', 'Piano digital de 88 teclas com ação de martelo e som de piano de cauda. Indicado para estudar piano, do nível iniciante ao intermediário.', 2, 1, 2025, 2940.00, 3, true, '2026-12-02 13:29:18.887778-03', '7890000000021', 11.50, 15.0, 133.0, 30.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (9, 'INST-0011', 'Violão Yamaha C40', 'Violão clássico de cordas de nylon, tampo em spruce. Som suave, ideal para iniciantes, MPB, bossa nova e música clássica.', 2, 1, 2025, 560.00, 10, true, '2026-12-02 13:29:18.887778-03', '7890000000011', 2.00, 102.0, 38.0, 12.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (10, 'INST-0024', 'Pedal Boss DD-8 Digital Delay', 'Delay com modos analógico, tape, reverse e até 10 segundos de repetição. Versátil para rock, blues e pop.', 3, 1, 2025, 1120.00, 4, true, '2026-12-02 13:29:18.887778-03', '7890000000024', 0.40, 5.9, 12.9, 7.3);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (11, 'INST-0022', 'Pedal Boss BD-2 Blues Driver', 'Overdrive de resposta dinâmica que imita um amplificador valvulado saturado. Referência no blues e no rock clássico.', 3, 1, 2025, 770.00, 6, true, '2026-12-02 13:29:18.887778-03', '7890000000022', 0.40, 5.9, 12.9, 7.3);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (12, 'INST-0015', 'Amplificador Boss Katana-50 MkII', 'Amplificador de guitarra de 50 W com cinco tipos de timbre, efeitos embutidos e seletor de potência de 0,5 W para estudo em casa. Saída para fone.', 3, 1, 2025, 1680.00, 4, true, '2026-12-02 13:29:18.887778-03', '7890000000015', 11.00, 40.0, 38.0, 22.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (13, 'INST-0025', 'Interface Focusrite Scarlett Solo', 'Interface de áudio USB com uma entrada de microfone com phantom 48 V e uma entrada de instrumento. Ideal para quem grava sozinho em casa.', 4, 1, 2025, 840.00, 6, true, '2026-12-02 13:29:18.887778-03', '7890000000025', 0.50, 5.0, 18.0, 11.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (14, 'INST-0013', 'Baixo Squier Affinity Precision Bass PJ', 'Baixo de 4 cordas com captadores Precision e Jazz Bass. Versátil e confortável, indicado para iniciantes e para rock, pop e funk.', 6, 1, 2025, 1190.00, 5, true, '2026-12-02 13:29:18.887778-03', '7890000000013', 4.20, 115.0, 35.0, 6.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (15, 'INST-0007', 'Guitarra Squier Affinity Stratocaster', 'Guitarra de entrada com corpo leve em poplar, braço em maple e três captadores single-coil. Indicada para iniciantes, toca bem rock, blues e pop.', 6, 1, 2025, 980.00, 6, true, '2026-12-02 13:29:18.887778-03', '7890000000007', 3.60, 100.0, 35.0, 6.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (16, 'INST-0023', 'Pedal Ibanez TS9 Tube Screamer', 'Overdrive clássico com médios realçados e ganho moderado. Muito usado no blues e antes de distorções para dar mais corpo.', 7, 1, 2025, 840.00, 5, true, '2026-12-02 13:29:18.887778-03', '7890000000023', 0.40, 5.9, 12.9, 7.3);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (17, 'INST-0014', 'Baixo Ibanez GSR200', 'Baixo de 4 cordas com braço fino, captadores PJ e equalizador ativo de graves. Ótimo para slap e funk, para nível iniciante e intermediário.', 7, 1, 2025, 1260.00, 4, true, '2026-12-02 13:29:18.887778-03', '7890000000014', 4.20, 115.0, 35.0, 6.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (18, 'INST-0008', 'Guitarra Ibanez RG421', 'Braço Wizard III fino e rápido, dois humbuckers Quantum de saída alta e ponte fixa. Voltada para rock pesado e metal, para nível intermediário.', 7, 1, 2025, 1820.00, 4, true, '2026-12-02 13:29:18.887778-03', '7890000000008', 3.60, 100.0, 35.0, 6.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (19, 'INST-0009', 'Guitarra Epiphone Les Paul Standard 60s', 'Corpo em mogno com tampo em maple, dois humbuckers ProBucker e timbre encorpado. Clássica do rock e do blues, para nível intermediário.', 8, 1, 2024, 2240.00, 3, true, '2026-12-02 13:29:18.887778-03', '7890000000009', 3.60, 100.0, 35.0, 6.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (20, 'INST-0010', 'Guitarra Gibson SG Standard', 'Corpo em mogno, captadores 490R e 490T, acabamento nitrocelulose. Instrumento profissional para rock e hard rock, para nível avançado.', 9, 1, 2024, 5600.00, 2, true, '2026-12-02 13:29:18.887778-03', '7890000000010', 3.60, 100.0, 35.0, 6.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (21, 'INST-0012', 'Violão Takamine GD11M-NS', 'Violão folk de cordas de aço, tampo em mogno, corpo dreadnought. Som brilhante e projetado, comum no pop, folk e sertanejo.', 10, 1, 2025, 1540.00, 4, true, '2026-12-02 13:29:18.887778-03', '7890000000012', 2.00, 102.0, 38.0, 12.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (22, 'INST-0017', 'Amplificador Ampeg Rocket Bass RB-108', 'Amplificador de baixo de 30 W com alto-falante de 8 polegadas e equalizador de 3 bandas. Para estudo e ensaios pequenos.', 11, 1, 2025, 980.00, 4, true, '2026-12-02 13:29:18.887778-03', '7890000000017', 11.00, 40.0, 38.0, 22.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (23, 'INST-0018', 'Teclado Casio CT-S300', 'Teclado de 61 teclas sensíveis ao toque, 400 timbres e conexão USB-MIDI. Leve e barato, indicado para iniciantes e para usar como controlador.', 12, 1, 2025, 840.00, 7, true, '2026-12-02 13:29:18.887778-03', '7890000000018', 5.00, 12.0, 95.0, 30.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (24, 'INST-0019', 'Sintetizador Roland Juno-DS61', 'Sintetizador de 61 teclas com mais de 1.000 timbres, sequenciador e entrada de microfone. Para palco e produção, nível intermediário.', 13, 1, 2024, 4200.00, 2, true, '2026-12-02 13:29:18.887778-03', '7890000000019', 5.20, 12.0, 100.0, 30.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (25, 'INST-0020', 'Controlador MIDI Arturia MiniLab 3', 'Controlador de 25 miniteclas, 8 pads e 8 knobs, conexão USB. Não produz som sozinho: controla programas de produção musical no computador.', 14, 1, 2025, 980.00, 5, true, '2026-12-02 13:29:18.887778-03', '7890000000020', 0.80, 5.0, 35.0, 18.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (26, 'INST-0026', 'Interface Behringer UMC404HD', 'Interface de áudio USB com quatro entradas de microfone ou instrumento e pré-amplificadores Midas. Para gravar vários instrumentos ao mesmo tempo.', 15, 1, 2024, 980.00, 4, true, '2026-12-02 13:29:18.887778-03', '7890000000026', 0.50, 5.0, 18.0, 11.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (27, 'INST-0028', 'Fone de Ouvido Audio-Technica ATH-M50x', 'Fone fechado de estúdio com resposta equilibrada, usado para gravação e mixagem. Cabo destacável.', 16, 1, 2025, 1050.00, 5, true, '2026-12-02 13:29:18.887778-03', '7890000000028', 0.29, 20.0, 18.0, 8.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (28, 'INST-0027', 'Microfone Audio-Technica AT2020', 'Microfone condensador cardioide para voz e violão em home studio. Usa cabo XLR e precisa de phantom power de 48 V.', 16, 1, 2025, 700.00, 5, true, '2026-12-02 13:29:18.887778-03', '7890000000027', 0.35, 16.0, 5.0, 5.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (29, 'INST-0029', 'Cabo P10 Santo Angelo 3 m', 'Cabo de instrumento P10-P10 de 3 metros, para guitarra, baixo e teclado. Não serve para microfone XLR.', 17, 1, 2026, 49.00, 30, true, '2026-12-02 13:29:18.887778-03', '7890000000029', 0.30, 15.0, 15.0, 5.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (30, 'INST-0034', 'Capotraste Dunlop Trigger', 'Capotraste de mola para violão e guitarra. Permite mudar o tom da música sem mudar o desenho dos acordes.', 18, 1, 2025, 98.00, 15, true, '2026-12-02 13:29:18.887778-03', '7890000000034', 0.05, 9.0, 6.0, 3.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (31, 'INST-0030', 'Palhetas Dunlop Tortex (12 unidades)', 'Pacote com 12 palhetas Tortex de espessura média, de boa pegada. Para guitarra e violão de aço.', 18, 1, 2026, 42.00, 40, true, '2026-12-02 13:29:18.887778-03', '7890000000030', 0.02, 8.0, 6.0, 1.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (32, 'INST-0031', 'Afinador Snark ST-8', 'Afinador de clipe cromático, funciona por vibração. Serve para guitarra, violão, baixo e ukulele.', 19, 1, 2025, 84.00, 20, true, '2026-12-02 13:29:18.887778-03', '7890000000031', 0.05, 8.0, 5.0, 4.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (33, 'INST-0033', 'Encordoamento Nylon D''Addario EJ45', 'Encordoamento de nylon de tensão normal para violão clássico. Som quente, ideal para MPB e bossa nova.', 20, 1, 2026, 70.00, 20, true, '2026-12-02 13:29:18.887778-03', '7890000000033', 0.06, 12.0, 12.0, 1.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (34, 'INST-0032', 'Cordas de Baixo D''Addario EXL170', 'Encordoamento para baixo de 4 cordas, calibre .045-.100, aço niquelado. Timbre brilhante, bom para slap.', 20, 1, 2026, 154.00, 15, true, '2026-12-02 13:29:18.887778-03', '7890000000032', 0.06, 12.0, 12.0, 1.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (35, 'INST-0035', 'Afinador Snark SN-5 (modelo 2019)', 'Afinador cromático de clipe para violão, guitarra e baixo. Modelo antigo, sem reposição pelo fabricante.', 19, 1, 2019, 45.00, 0, true, '2025-03-10 10:00:00-03', '7890000000035', 0.05, 8.0, 5.0, 4.0);
INSERT INTO public.instrumento (id, codigo, nome, descricao, fabricante_id, grupo_precificacao_id, ano_fabricacao, valor_venda, quantidade_estoque, ativo, criado_em, codigo_barras, peso_kg, altura_cm, largura_cm, profundidade_cm) VALUES (36, 'INST-0036', 'Pedal Boss DS-2 Turbo Distortion', 'Pedal de distorção com dois modos (I e II) e ganho extra no modo Turbo.', 3, 1, 2020, 770.00, 0, false, '2025-02-01 10:00:00-03', '7890000000036', 0.40, 5.9, 12.9, 7.3);


--
-- Data for Name: autorizacao_preco; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: bandeira; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.bandeira (id, nome, ativo) VALUES (1, 'Visa', true);
INSERT INTO public.bandeira (id, nome, ativo) VALUES (2, 'Mastercard', true);
INSERT INTO public.bandeira (id, nome, ativo) VALUES (3, 'Elo', true);
INSERT INTO public.bandeira (id, nome, ativo) VALUES (4, 'American Express', true);
INSERT INTO public.bandeira (id, nome, ativo) VALUES (5, 'Hipercard', true);
INSERT INTO public.bandeira (id, nome, ativo) VALUES (6, 'Diners Club', true);


--
-- Data for Name: usuario; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.usuario (id, email, senha, papel, ativo, criado_em, atualizado_em) VALUES (1, 'cliente@gakkistore.com', '$2b$10$WRYPBKQjKxEzXdOyu3jBP.T1/ZXfi1zuJiDO9IqwBG69IwhnAYf42', 'CLIENTE', true, '2026-12-02 13:29:18.710368-03', NULL);
INSERT INTO public.usuario (id, email, senha, papel, ativo, criado_em, atualizado_em) VALUES (2, 'admin@gakkistore.com', '$2b$10$m4f.6DXG/7LJS7rtFDcXnulz8Pyk9vDuMU3624gOAounSeTdGaCx.', 'ADMINISTRADOR', true, '2026-12-02 13:29:18.710368-03', NULL);
INSERT INTO public.usuario (id, email, senha, papel, ativo, criado_em, atualizado_em) VALUES (3, 'maria.souza@example.com', '$2b$10$m66Kspniko4ebOfprGQ0GuEP0HxmE3w/9KNwDhOa11Z6oydAmLApK', 'CLIENTE', true, '2026-12-02 13:29:18.710368-03', NULL);
INSERT INTO public.usuario (id, email, senha, papel, ativo, criado_em, atualizado_em) VALUES (4, 'joao.pereira@example.com', '$2b$10$aADwIyArl9MByKPXNabtHOd8WewYKZYi0S0iAz8peyCZWLR9o8WL.', 'CLIENTE', true, '2026-12-02 13:29:18.710368-03', NULL);
INSERT INTO public.usuario (id, email, senha, papel, ativo, criado_em, atualizado_em) VALUES (5, 'beatriz.lima@example.com', '$2b$10$SmBvizRSj.tswK9D/CJz4uYaWM8pmSkJ4ScAjIwyiH6DdOkOi464G', 'CLIENTE', false, '2026-12-02 13:29:18.710368-03', NULL);
INSERT INTO public.usuario (id, email, senha, papel, ativo, criado_em, atualizado_em) VALUES (6, 'lucas.ferreira@example.com', '$2b$10$m66Kspniko4ebOfprGQ0GuEP0HxmE3w/9KNwDhOa11Z6oydAmLApK', 'CLIENTE', true, '2026-12-02 13:29:18.887778-03', NULL);
INSERT INTO public.usuario (id, email, senha, papel, ativo, criado_em, atualizado_em) VALUES (7, 'carla.mendes@example.com', '$2b$10$m66Kspniko4ebOfprGQ0GuEP0HxmE3w/9KNwDhOa11Z6oydAmLApK', 'CLIENTE', true, '2026-12-02 13:29:18.887778-03', NULL);
INSERT INTO public.usuario (id, email, senha, papel, ativo, criado_em, atualizado_em) VALUES (8, 'rafael.costa@example.com', '$2b$10$m66Kspniko4ebOfprGQ0GuEP0HxmE3w/9KNwDhOa11Z6oydAmLApK', 'CLIENTE', true, '2026-12-02 13:29:18.887778-03', NULL);
INSERT INTO public.usuario (id, email, senha, papel, ativo, criado_em, atualizado_em) VALUES (9, 'ana.ribeiro@example.com', '$2b$10$m66Kspniko4ebOfprGQ0GuEP0HxmE3w/9KNwDhOa11Z6oydAmLApK', 'CLIENTE', true, '2026-12-02 13:29:18.887778-03', NULL);
INSERT INTO public.usuario (id, email, senha, papel, ativo, criado_em, atualizado_em) VALUES (10, 'gerente@gakkistore.com', '$2b$10$EAIH1AH0CrFkZsE3Rkqw3uK2Ib9GdtQ/bB/pBEVXXhohYlxiQOTJ6', 'GERENTE_VENDAS', true, '2026-12-04 18:59:37.743005-03', NULL);


--
-- Data for Name: cliente; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.cliente (id, usuario_id, codigo, nome, cpf, genero, data_nascimento, telefone_tipo, telefone_ddd, telefone_numero, criado_em, atualizado_em) VALUES (1, 1, 'CLI-0001', 'Cliente Demonstração', '27726568100', 'NAO_INFORMADO', '1995-03-12', 'CELULAR', '11', '988887777', '2026-12-02 13:29:18.710368-03', NULL);
INSERT INTO public.cliente (id, usuario_id, codigo, nome, cpf, genero, data_nascimento, telefone_tipo, telefone_ddd, telefone_numero, criado_em, atualizado_em) VALUES (2, 3, 'CLI-0002', 'Maria Souza', '29528926444', 'FEMININO', '1988-07-24', 'CELULAR', '19', '977776666', '2026-12-02 13:29:18.710368-03', NULL);
INSERT INTO public.cliente (id, usuario_id, codigo, nome, cpf, genero, data_nascimento, telefone_tipo, telefone_ddd, telefone_numero, criado_em, atualizado_em) VALUES (3, 4, 'CLI-0003', 'João Pereira', '73191675140', 'MASCULINO', '2001-11-05', 'RESIDENCIAL', '13', '33334444', '2026-12-02 13:29:18.710368-03', NULL);
INSERT INTO public.cliente (id, usuario_id, codigo, nome, cpf, genero, data_nascimento, telefone_tipo, telefone_ddd, telefone_numero, criado_em, atualizado_em) VALUES (4, 5, 'CLI-0004', 'Beatriz Lima', '03365020284', 'FEMININO', '1999-01-30', 'COMERCIAL', '11', '955554444', '2026-12-02 13:29:18.710368-03', NULL);
INSERT INTO public.cliente (id, usuario_id, codigo, nome, cpf, genero, data_nascimento, telefone_tipo, telefone_ddd, telefone_numero, criado_em, atualizado_em) VALUES (5, 9, 'CLI-0005', 'Ana Ribeiro', '03915480347', 'FEMININO', '2004-12-08', 'CELULAR', '13', '994567890', '2026-12-02 13:29:18.887778-03', NULL);
INSERT INTO public.cliente (id, usuario_id, codigo, nome, cpf, genero, data_nascimento, telefone_tipo, telefone_ddd, telefone_numero, criado_em, atualizado_em) VALUES (6, 7, 'CLI-0006', 'Carla Mendes', '03693258180', 'FEMININO', '2000-09-02', 'CELULAR', '11', '992345678', '2026-12-02 13:29:18.887778-03', NULL);
INSERT INTO public.cliente (id, usuario_id, codigo, nome, cpf, genero, data_nascimento, telefone_tipo, telefone_ddd, telefone_numero, criado_em, atualizado_em) VALUES (7, 6, 'CLI-0007', 'Lucas Ferreira', '03582147002', 'MASCULINO', '1997-05-14', 'CELULAR', '11', '991234567', '2026-12-02 13:29:18.887778-03', NULL);
INSERT INTO public.cliente (id, usuario_id, codigo, nome, cpf, genero, data_nascimento, telefone_tipo, telefone_ddd, telefone_numero, criado_em, atualizado_em) VALUES (8, 8, 'CLI-0008', 'Rafael Costa', '03804369227', 'MASCULINO', '1993-02-20', 'CELULAR', '19', '993456789', '2026-12-02 13:29:18.887778-03', NULL);


--
-- Data for Name: carrinho; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: cartao; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.cartao (id, cliente_id, bandeira_id, apelido, ultimos_digitos, nome_titular, validade_mes, validade_ano, preferencial) VALUES (1, 1, 1, 'Cartão principal', '4321', 'CLIENTE DEMONSTRACAO', 12, 2029, true);
INSERT INTO public.cartao (id, cliente_id, bandeira_id, apelido, ultimos_digitos, nome_titular, validade_mes, validade_ano, preferencial) VALUES (2, 1, 2, 'Cartão reserva', '9876', 'CLIENTE DEMONSTRACAO', 6, 2028, false);
INSERT INTO public.cartao (id, cliente_id, bandeira_id, apelido, ultimos_digitos, nome_titular, validade_mes, validade_ano, preferencial) VALUES (3, 2, 3, 'Cartão de Maria', '9911', 'MARIA SOUZA', 3, 2030, true);
INSERT INTO public.cartao (id, cliente_id, bandeira_id, apelido, ultimos_digitos, nome_titular, validade_mes, validade_ano, preferencial) VALUES (4, 3, 1, 'Cartão de João', '5544', 'JOAO PEREIRA', 8, 2030, true);
INSERT INTO public.cartao (id, cliente_id, bandeira_id, apelido, ultimos_digitos, nome_titular, validade_mes, validade_ano, preferencial) VALUES (5, 5, 1, 'Cartão principal', '9753', 'ANA RIBEIRO', 10, 2030, true);
INSERT INTO public.cartao (id, cliente_id, bandeira_id, apelido, ultimos_digitos, nome_titular, validade_mes, validade_ano, preferencial) VALUES (6, 6, 1, 'Cartão principal', '1357', 'CARLA MENDES', 10, 2030, true);
INSERT INTO public.cartao (id, cliente_id, bandeira_id, apelido, ultimos_digitos, nome_titular, validade_mes, validade_ano, preferencial) VALUES (7, 7, 2, 'Cartão principal', '2468', 'LUCAS FERREIRA', 10, 2030, true);
INSERT INTO public.cartao (id, cliente_id, bandeira_id, apelido, ultimos_digitos, nome_titular, validade_mes, validade_ano, preferencial) VALUES (8, 8, 3, 'Cartão principal', '8642', 'RAFAEL COSTA', 10, 2030, true);


--
-- Data for Name: categoria; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.categoria (id, nome) VALUES (1, 'Guitarras');
INSERT INTO public.categoria (id, nome) VALUES (2, 'Teclados');
INSERT INTO public.categoria (id, nome) VALUES (3, 'Pedais');
INSERT INTO public.categoria (id, nome) VALUES (4, 'Interfaces de Áudio');
INSERT INTO public.categoria (id, nome) VALUES (5, 'Acessórios');
INSERT INTO public.categoria (id, nome) VALUES (6, 'Violões');
INSERT INTO public.categoria (id, nome) VALUES (7, 'Baixos');
INSERT INTO public.categoria (id, nome) VALUES (8, 'Amplificadores');


--
-- Data for Name: conversa_chat; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.conversa_chat (id, cliente_id, iniciada_em) VALUES (1, 2, '2026-10-14 11:00:00-03');
INSERT INTO public.conversa_chat (id, cliente_id, iniciada_em) VALUES (2, 3, '2026-10-22 22:10:00-03');
INSERT INTO public.conversa_chat (id, cliente_id, iniciada_em) VALUES (3, 7, '2026-11-10 20:15:00-03');
INSERT INTO public.conversa_chat (id, cliente_id, iniciada_em) VALUES (4, 7, '2026-11-02 18:40:00-03');
INSERT INTO public.conversa_chat (id, cliente_id, iniciada_em) VALUES (5, 7, '2026-10-18 21:00:00-03');
INSERT INTO public.conversa_chat (id, cliente_id, iniciada_em) VALUES (6, 7, '2026-10-05 19:10:00-03');
INSERT INTO public.conversa_chat (id, cliente_id, iniciada_em) VALUES (7, 6, '2026-11-05 10:30:00-03');
INSERT INTO public.conversa_chat (id, cliente_id, iniciada_em) VALUES (8, 6, '2026-10-20 16:00:00-03');
INSERT INTO public.conversa_chat (id, cliente_id, iniciada_em) VALUES (9, 6, '2026-10-07 14:20:00-03');
INSERT INTO public.conversa_chat (id, cliente_id, iniciada_em) VALUES (10, 8, '2026-11-07 18:00:00-03');
INSERT INTO public.conversa_chat (id, cliente_id, iniciada_em) VALUES (11, 8, '2026-10-25 19:30:00-03');
INSERT INTO public.conversa_chat (id, cliente_id, iniciada_em) VALUES (12, 8, '2026-10-09 20:00:00-03');
INSERT INTO public.conversa_chat (id, cliente_id, iniciada_em) VALUES (13, 5, '2026-11-03 17:45:00-03');
INSERT INTO public.conversa_chat (id, cliente_id, iniciada_em) VALUES (14, 5, '2026-10-12 15:00:00-03');


--
-- Data for Name: endereco; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.endereco (id, cliente_id, apelido, tipo_residencia, tipo_logradouro, logradouro, numero, complemento, bairro, cep, cidade, estado, pais, observacoes, entrega, cobranca, principal) VALUES (1, 1, 'Casa', 'APARTAMENTO', 'RUA', 'das Guitarras', '123', 'Apto 42', 'Centro', '01000000', 'São Paulo', 'SP', 'Brasil', NULL, true, true, true);
INSERT INTO public.endereco (id, cliente_id, apelido, tipo_residencia, tipo_logradouro, logradouro, numero, complemento, bairro, cep, cidade, estado, pais, observacoes, entrega, cobranca, principal) VALUES (2, 1, 'Trabalho', 'OUTRO', 'AVENIDA', 'Paulista', '1000', 'Conjunto 12', 'Bela Vista', '01310100', 'São Paulo', 'SP', 'Brasil', 'Entregar na portaria', true, false, false);
INSERT INTO public.endereco (id, cliente_id, apelido, tipo_residencia, tipo_logradouro, logradouro, numero, complemento, bairro, cep, cidade, estado, pais, observacoes, entrega, cobranca, principal) VALUES (3, 2, 'Casa', 'CASA', 'AVENIDA', 'Central', '500', NULL, 'Cambuí', '13025000', 'Campinas', 'SP', 'Brasil', NULL, true, true, true);
INSERT INTO public.endereco (id, cliente_id, apelido, tipo_residencia, tipo_logradouro, logradouro, numero, complemento, bairro, cep, cidade, estado, pais, observacoes, entrega, cobranca, principal) VALUES (4, 3, 'Casa', 'CONDOMINIO', 'RUA', 'das Palmeiras', '44', 'Bloco B', 'Gonzaga', '11055000', 'Santos', 'SP', 'Brasil', NULL, true, true, true);
INSERT INTO public.endereco (id, cliente_id, apelido, tipo_residencia, tipo_logradouro, logradouro, numero, complemento, bairro, cep, cidade, estado, pais, observacoes, entrega, cobranca, principal) VALUES (5, 4, 'Casa', 'APARTAMENTO', 'TRAVESSA', 'dos Sinos', '7', NULL, 'Vila Mariana', '04101000', 'São Paulo', 'SP', 'Brasil', NULL, true, true, true);
INSERT INTO public.endereco (id, cliente_id, apelido, tipo_residencia, tipo_logradouro, logradouro, numero, complemento, bairro, cep, cidade, estado, pais, observacoes, entrega, cobranca, principal) VALUES (6, 7, 'Casa', 'APARTAMENTO', 'RUA', 'Teodoro Sampaio', '820', NULL, 'Pinheiros', '05405000', 'São Paulo', 'SP', 'Brasil', NULL, true, true, true);
INSERT INTO public.endereco (id, cliente_id, apelido, tipo_residencia, tipo_logradouro, logradouro, numero, complemento, bairro, cep, cidade, estado, pais, observacoes, entrega, cobranca, principal) VALUES (7, 6, 'Casa', 'APARTAMENTO', 'RUA', 'Fradique Coutinho', '315', NULL, 'Vila Madalena', '05416010', 'São Paulo', 'SP', 'Brasil', NULL, true, true, true);
INSERT INTO public.endereco (id, cliente_id, apelido, tipo_residencia, tipo_logradouro, logradouro, numero, complemento, bairro, cep, cidade, estado, pais, observacoes, entrega, cobranca, principal) VALUES (8, 8, 'Casa', 'APARTAMENTO', 'AVENIDA', 'Norte-Sul', '1200', NULL, 'Cambuí', '13025320', 'Campinas', 'SP', 'Brasil', NULL, true, true, true);
INSERT INTO public.endereco (id, cliente_id, apelido, tipo_residencia, tipo_logradouro, logradouro, numero, complemento, bairro, cep, cidade, estado, pais, observacoes, entrega, cobranca, principal) VALUES (9, 5, 'Casa', 'APARTAMENTO', 'RUA', 'Bahia', '77', NULL, 'Gonzaga', '11065430', 'Santos', 'SP', 'Brasil', NULL, true, true, true);


--
-- Data for Name: pedido; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (1, 'PED-90016', 2, 3, 'EM_TRANSPORTE', 15.00, 2815.00, '2026-09-23 10:50:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (2, 'PED-90015', 2, 3, 'ENTREGUE', 15.00, 1275.00, '2026-09-16 14:00:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (3, 'PED-90012', 2, 3, 'ENTREGUE', 35.00, 210.00, '2026-08-12 12:00:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (4, 'PED-90011', 2, 3, 'ENTREGUE', 20.00, 3520.00, '2026-07-21 17:00:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (5, 'PED-90009', 2, 3, 'APROVADA', 15.00, 1415.00, '2026-06-25 08:40:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (6, 'PED-90007', 2, 3, 'ENTREGUE', 15.00, 1275.00, '2026-06-03 13:00:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (7, 'PED-90005', 2, 3, 'ENTREGUE', 30.00, 1535.00, '2026-05-14 16:45:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (8, 'PED-90003', 2, 3, 'REPROVADA', 15.00, 2815.00, '2026-04-22 09:15:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (9, 'PED-90001', 2, 3, 'ENTREGUE', 15.00, 1415.00, '2026-04-08 10:00:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (10, 'PED-90017', 3, 4, 'ENTREGUE', 15.00, 715.00, '2026-09-30 23:30:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (11, 'PED-90014', 3, 4, 'ENTREGUE', 20.00, 2120.00, '2026-09-04 09:00:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (12, 'PED-90013', 3, 4, 'REPROVADA', 15.00, 1275.00, '2026-08-19 19:25:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (13, 'PED-90010', 3, 4, 'ENTREGUE', 20.00, 2820.00, '2026-07-09 10:30:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (14, 'PED-90008', 3, 4, 'ENTREGUE', 15.00, 715.00, '2026-06-18 15:10:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (15, 'PED-90006', 3, 4, 'EM_TRANSPORTE', 15.00, 715.00, '2026-05-27 10:20:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (16, 'PED-90004', 3, 4, 'ENTREGUE', 15.00, 2815.00, '2026-05-06 11:00:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (17, 'PED-90002', 3, 4, 'ENTREGUE', 20.00, 1420.00, '2026-04-15 14:30:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (18, 'PED-91001', 3, 4, 'ENTREGUE', 15.00, 1275.00, '2025-01-04 10:05:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (19, 'PED-91002', 3, 4, 'ENTREGUE', 15.00, 1415.00, '2025-01-10 20:00:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (20, 'PED-91003', 2, 3, 'ENTREGUE', 20.00, 1735.00, '2025-02-17 21:05:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (21, 'PED-91004', 2, 3, 'ENTREGUE', 25.00, 1495.00, '2025-02-18 21:50:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (22, 'PED-91005', 3, 4, 'ENTREGUE', 25.00, 1495.00, '2025-03-07 18:55:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (23, 'PED-91006', 3, 4, 'ENTREGUE', 20.00, 2120.00, '2025-03-09 09:45:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (24, 'PED-91007', 2, 3, 'ENTREGUE', 20.00, 1735.00, '2025-03-26 10:15:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (25, 'PED-91008', 3, 4, 'ENTREGUE', 25.00, 130.00, '2025-04-03 08:20:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (26, 'PED-91009', 2, 3, 'ENTREGUE', 20.00, 1420.00, '2025-04-09 14:30:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (27, 'PED-91010', 2, 3, 'ENTREGUE', 15.00, 2815.00, '2025-04-30 11:20:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (28, 'PED-91011', 3, 4, 'ENTREGUE', 15.00, 1415.00, '2025-05-02 18:20:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (29, 'PED-91012', 3, 4, 'ENTREGUE', 15.00, 715.00, '2025-05-26 10:50:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (30, 'PED-91013', 2, 3, 'ENTREGUE', 25.00, 1495.00, '2025-05-27 18:50:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (31, 'PED-91014', 3, 4, 'ENTREGUE', 15.00, 715.00, '2025-06-06 18:40:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (32, 'PED-91015', 2, 3, 'ENTREGUE', 25.00, 1495.00, '2025-06-09 19:15:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (33, 'PED-91016', 2, 3, 'ENTREGUE', 15.00, 1695.00, '2025-06-12 09:25:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (34, 'PED-91017', 2, 3, 'ENTREGUE', 15.00, 1415.00, '2025-07-01 22:20:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (35, 'PED-91018', 2, 3, 'ENTREGUE', 15.00, 1275.00, '2025-07-10 13:20:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (36, 'PED-91019', 3, 4, 'ENTREGUE', 15.00, 1695.00, '2025-07-15 21:45:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (37, 'PED-91020', 3, 4, 'ENTREGUE', 25.00, 1495.00, '2025-08-10 12:10:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (38, 'PED-91021', 2, 3, 'ENTREGUE', 25.00, 1495.00, '2025-08-20 13:45:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (39, 'PED-91022', 3, 4, 'ENTREGUE', 15.00, 715.00, '2025-09-02 20:25:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (40, 'PED-91023', 3, 4, 'ENTREGUE', 20.00, 4080.00, '2025-09-12 11:30:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (41, 'PED-91024', 2, 3, 'ENTREGUE', 15.00, 2815.00, '2025-10-02 17:00:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (42, 'PED-91025', 3, 4, 'ENTREGUE', 20.00, 1420.00, '2025-10-04 08:05:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (43, 'PED-91026', 3, 4, 'ENTREGUE', 25.00, 130.00, '2025-10-06 18:15:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (44, 'PED-91027', 3, 4, 'ENTREGUE', 15.00, 715.00, '2025-10-24 15:00:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (45, 'PED-91028', 2, 3, 'ENTREGUE', 15.00, 715.00, '2025-11-07 08:20:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (46, 'PED-91029', 2, 3, 'ENTREGUE', 25.00, 1495.00, '2025-11-08 14:20:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (47, 'PED-91030', 3, 4, 'REPROVADA', 15.00, 1415.00, '2025-11-14 17:05:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (48, 'PED-91031', 2, 3, 'ENTREGUE', 20.00, 4080.00, '2025-11-15 15:30:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (49, 'PED-91032', 2, 3, 'ENTREGUE', 15.00, 1415.00, '2025-11-21 13:20:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (50, 'PED-91033', 3, 4, 'ENTREGUE', 15.00, 2815.00, '2025-11-30 21:30:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (51, 'PED-91034', 2, 3, 'ENTREGUE', 20.00, 2120.00, '2025-12-07 21:20:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (52, 'PED-91035', 2, 3, 'ENTREGUE', 20.00, 2120.00, '2025-12-09 14:45:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (53, 'PED-91036', 2, 3, 'ENTREGUE', 15.00, 1415.00, '2025-12-11 21:10:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (54, 'PED-91037', 3, 4, 'ENTREGUE', 15.00, 1275.00, '2025-12-13 19:30:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (55, 'PED-91038', 2, 3, 'ENTREGUE', 20.00, 2120.00, '2025-12-21 11:10:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (56, 'PED-91039', 2, 3, 'ENTREGUE', 15.00, 1415.00, '2025-12-22 14:30:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (57, 'PED-91040', 2, 3, 'ENTREGUE', 35.00, 210.00, '2025-12-26 10:50:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (58, 'PED-91041', 3, 4, 'ENTREGUE', 15.00, 2815.00, '2025-12-29 22:40:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (59, 'PED-91042', 2, 3, 'ENTREGUE', 15.00, 1415.00, '2026-01-01 15:40:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (60, 'PED-91043', 2, 3, 'ENTREGUE', 35.00, 210.00, '2026-01-03 08:25:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (61, 'PED-91044', 3, 4, 'ENTREGUE', 20.00, 2120.00, '2026-02-17 21:25:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (62, 'PED-91045', 3, 4, 'REPROVADA', 25.00, 130.00, '2026-02-25 14:15:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (63, 'PED-91046', 3, 4, 'ENTREGUE', 15.00, 715.00, '2026-03-08 09:05:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (64, 'PED-91047', 3, 4, 'ENTREGUE', 15.00, 1415.00, '2026-03-13 16:30:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (65, 'PED-91048', 3, 4, 'ENTREGUE', 15.00, 715.00, '2026-03-25 09:50:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (66, 'PED-91049', 2, 3, 'ENTREGUE', 15.00, 715.00, '2026-10-10 20:40:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (67, 'PED-91050', 2, 3, 'ENTREGUE', 25.00, 1495.00, '2026-10-21 19:10:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (68, 'PED-91051', 3, 4, 'ENTREGUE', 15.00, 1695.00, '2026-10-27 16:00:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (69, 'PED-91052', 3, 4, 'REPROVADA', 15.00, 1275.00, '2026-10-30 09:40:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (70, 'PED-91053', 3, 4, 'ENTREGUE', 25.00, 1495.00, '2026-11-02 13:15:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (71, 'PED-91054', 2, 3, 'ENTREGUE', 15.00, 1275.00, '2026-11-05 18:00:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (72, 'PED-91055', 3, 4, 'EM_TRANSPORTE', 15.00, 2815.00, '2026-11-08 16:35:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (73, 'PED-91056', 3, 4, 'APROVADA', 15.00, 1275.00, '2026-11-10 22:40:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (74, 'PED-92004', 7, 6, 'ENTREGUE', 20.00, 825.00, '2026-02-14 16:15:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (75, 'PED-92003', 7, 6, 'ENTREGUE', 20.00, 762.00, '2025-11-28 10:40:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (76, 'PED-92002', 7, 6, 'ENTREGUE', 20.00, 699.00, '2025-08-22 19:05:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (77, 'PED-92001', 7, 6, 'ENTREGUE', 25.00, 1075.00, '2025-05-10 15:20:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (78, 'PED-92007', 6, 7, 'ENTREGUE', 15.00, 1065.00, '2026-01-08 14:45:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (79, 'PED-92006', 6, 7, 'ENTREGUE', 15.00, 855.00, '2025-09-17 20:10:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (80, 'PED-92005', 6, 7, 'ENTREGUE', 15.00, 995.00, '2025-06-03 11:30:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (81, 'PED-92010', 8, 8, 'ENTREGUE', 15.00, 169.00, '2026-03-12 17:50:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (82, 'PED-92009', 8, 8, 'ENTREGUE', 15.00, 995.00, '2025-11-29 13:25:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (83, 'PED-92008', 8, 8, 'ENTREGUE', 20.00, 1259.00, '2025-08-05 18:00:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (84, 'PED-92012', 5, 9, 'ENTREGUE', 15.00, 85.00, '2026-03-02 19:40:00-03');
INSERT INTO public.pedido (id, numero, cliente_id, endereco_entrega_id, status, valor_frete, valor_total, criado_em) VALUES (85, 'PED-92011', 5, 9, 'ENTREGUE', 20.00, 664.00, '2026-01-20 09:15:00-03');


--
-- Data for Name: cupom; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.cupom (id, codigo, tipo, cliente_id, valor, utilizado, pedido_utilizacao_id, criado_em) VALUES (1, 'TROCA-0001', 'TROCA', 1, 20.00, false, NULL, '2026-12-02 13:29:18.710368-03');
INSERT INTO public.cupom (id, codigo, tipo, cliente_id, valor, utilizado, pedido_utilizacao_id, criado_em) VALUES (2, 'TROCA-0002', 'TROCA', 1, 40.00, false, NULL, '2026-12-02 13:29:18.710368-03');
INSERT INTO public.cupom (id, codigo, tipo, cliente_id, valor, utilizado, pedido_utilizacao_id, criado_em) VALUES (3, 'TROCA-0003', 'TROCA', 1, 35.00, false, NULL, '2026-12-02 13:29:18.710368-03');
INSERT INTO public.cupom (id, codigo, tipo, cliente_id, valor, utilizado, pedido_utilizacao_id, criado_em) VALUES (4, 'PROMO-0001', 'PROMOCIONAL', 1, 45.00, false, NULL, '2026-12-02 13:29:18.710368-03');


--
-- Data for Name: modelo_ia; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: mensagem_chat; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (1, 1, 'ASSISTENTE', 'Não. O frete é de R$ 15,00 para a primeira peça, mais R$ 5,00 por peça adicional, com um adicional de R$ 10,00 para entregas fora de São Paulo.', NULL, '2026-10-14 11:03:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (2, 1, 'CLIENTE', 'O frete é grátis?', NULL, '2026-10-14 11:02:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (3, 1, 'ASSISTENTE', 'Depois que o pedido é entregue, você pode pedir a troca na tela Meus Pedidos, escolhendo os itens. A loja autoriza a troca e, quando o produto volta, você recebe um cupom de troca com o valor dele, que pode ser usado em qualquer compra.', NULL, '2026-10-14 11:01:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (4, 1, 'CLIENTE', 'Como funciona a troca de um produto?', NULL, '2026-10-14 11:00:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (5, 2, 'ASSISTENTE', 'Desculpe, foi uma sugestão sem base no seu perfil. Pelo seu histórico, você compra pedais, teclados e interfaces de áudio, então o controlador Arturia MiniLab 3 (R$ 980,00) ou a interface Behringer UMC404HD (R$ 980,00), com quatro entradas, combinam mais com o que você usa. Se preencher suas preferências no perfil, consigo indicar opções mais certeiras.', NULL, '2026-10-22 22:15:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (6, 2, 'CLIENTE', 'Por que essa?', NULL, '2026-10-22 22:14:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (7, 2, 'ASSISTENTE', 'Recomendo a Guitarra Gibson SG Standard (R$ 5.600,00).', NULL, '2026-10-22 22:13:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (8, 2, 'CLIENTE', 'Me recomenda alguma coisa?', NULL, '2026-10-22 22:12:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (9, 2, 'ASSISTENTE', 'Dá, sim. No checkout você pode dividir o valor entre mais de um cartão, desde que cada um pague pelo menos R$ 10,00. Também dá para usar cupons de troca junto com os cartões.', NULL, '2026-10-22 22:11:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (10, 2, 'CLIENTE', 'Dá para pagar com dois cartões?', NULL, '2026-10-22 22:10:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (11, 3, 'ASSISTENTE', 'Recomendo o Boss DD-8 Digital Delay (R$ 1.120,00). Ele tem modos analógico, tape e reverse, com até 10 segundos de repetição. Para blues e rock, o modo analógico dá repetições mais quentes, que combinam com o BD-2 que você já tem.', NULL, '2026-11-10 20:18:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (12, 3, 'CLIENTE', 'Mas qual você recomenda?', NULL, '2026-11-10 20:17:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (13, 3, 'ASSISTENTE', 'Temos vários pedais no catálogo. Dê uma olhada na categoria Pedais.', NULL, '2026-11-10 20:16:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (14, 3, 'CLIENTE', 'Me indica um delay', NULL, '2026-11-10 20:15:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (15, 4, 'ASSISTENTE', 'O Boss DS-1 é uma distorção: tem mais ganho e um som mais agressivo, bom para rock. O Ibanez TS9 Tube Screamer é um overdrive: tem menos ganho, realça os médios e soa como um amplificador valvulado levemente saturado, o som típico do blues. Muitos guitarristas usam o TS9 antes do DS-1 para ter as duas sonoridades.', NULL, '2026-11-02 18:43:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (16, 4, 'CLIENTE', 'Qual a diferença entre o DS-1 e o TS9?', NULL, '2026-11-02 18:42:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (17, 4, 'ASSISTENTE', 'Você já comprou o Jogo de Cordas Elixir Nanoweb .010 (R$ 35,00), que tem um revestimento que dura mais que o de cordas comuns. Para a sua Stratocaster, ele continua sendo a melhor opção. Se quiser, leve também as Palhetas Dunlop Tortex (R$ 42,00, com 12 unidades), que você já usou antes.', NULL, '2026-11-02 18:41:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (18, 4, 'CLIENTE', 'Preciso de cordas de novo', NULL, '2026-11-02 18:40:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (19, 5, 'ASSISTENTE', 'Você tem razão, me desculpe. A Fender Telecaster Vintage II está esgotada e sem previsão de reposição. Entre as guitarras disponíveis no seu orçamento, a Epiphone Les Paul Standard 60s (R$ 2.240,00) é a melhor opção para blues rock.', NULL, '2026-10-18 21:05:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (20, 5, 'CLIENTE', 'Ela aparece como esgotada aqui.', NULL, '2026-10-18 21:04:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (21, 5, 'ASSISTENTE', 'A Fender Telecaster Vintage II é uma ótima escolha! Pode adicionar ao carrinho.', NULL, '2026-10-18 21:03:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (22, 5, 'CLIENTE', 'E a Telecaster Vintage II?', NULL, '2026-10-18 21:02:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (23, 5, 'ASSISTENTE', 'Temos duas opções no seu orçamento: a Epiphone Les Paul Standard 60s (R$ 2.240,00), com dois humbuckers ProBucker e timbre encorpado, ótima para rock e blues; e a Ibanez RG421 (R$ 1.820,00), com braço fino e captadores de saída alta, mais voltada para rock pesado e metal. Pelo seu gosto por blues rock, a Les Paul combina mais.', NULL, '2026-10-18 21:01:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (24, 5, 'CLIENTE', 'Tem alguma guitarra com humbucker até 2.500?', NULL, '2026-10-18 21:00:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (25, 6, 'ASSISTENTE', 'Serve, sim. O Katana-50 MkII tem um seletor que reduz a potência para 0,5 W, o que permite tocar em volume baixo sem perder o timbre, e tem saída para fone de ouvido. Ele funciona tanto para estudar em casa quanto para os ensaios da sua banda.', NULL, '2026-10-05 19:13:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (26, 6, 'CLIENTE', 'O Katana serve para tocar em casa também?', NULL, '2026-10-05 19:12:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (27, 6, 'ASSISTENTE', 'Pelo seu histórico, você já tem a Squier Affinity Stratocaster, o amplificador Fender Frontman 20G e os pedais Boss DS-1 e BD-2. Para blues, o que mais muda o timbre agora é o amplificador: o Boss Katana-50 MkII (R$ 1.680,00) tem 50 W, canal de crunch e efeitos embutidos, e combina com o BD-2 que você já usa. Se preferir um overdrive com médios mais marcados, o Ibanez TS9 Tube Screamer (R$ 840,00) é um clássico do blues. Os dois cabem no seu orçamento de até R$ 2.500,00.', NULL, '2026-10-05 19:11:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (28, 6, 'CLIENTE', 'Oi! Quero melhorar meu timbre de blues. O que vocês recomendam?', NULL, '2026-10-05 19:10:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (29, 7, 'ASSISTENTE', 'Você está certa, me desculpe pelo erro. O AT2020 usa cabo XLR, e o Cabo P10 Santo Angelo é para instrumentos, como guitarra e baixo. No momento não temos cabo XLR no catálogo.', NULL, '2026-11-05 10:35:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (30, 7, 'CLIENTE', 'Mas o AT2020 não usa XLR?', NULL, '2026-11-05 10:34:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (31, 7, 'ASSISTENTE', 'Sim, o Cabo P10 Santo Angelo 3 m (R$ 49,00) serve para o microfone.', NULL, '2026-11-05 10:33:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (32, 7, 'CLIENTE', 'Preciso de algum cabo para o microfone?', NULL, '2026-11-05 10:32:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (33, 7, 'ASSISTENTE', 'O ideal é ter os dois, mas o seu ATH-M50x já resolve boa parte do trabalho: ele tem resposta equilibrada e é usado em estúdios. No momento não temos monitores de referência no catálogo, então recomendo mixar no fone e conferir o resultado em outras caixas, como as do celular ou do carro.', NULL, '2026-11-05 10:31:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (34, 7, 'CLIENTE', 'Fone ou caixa de som para mixar?', NULL, '2026-11-05 10:30:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (35, 8, 'ASSISTENTE', 'Entendi. Para quem está começando, a Squier Affinity Stratocaster (R$ 980,00) é a mais indicada: é leve, confortável e versátil. Como você produz em casa, dá para ligá-la direto na entrada de instrumento da sua Scarlett Solo e gravar sem amplificador.', NULL, '2026-10-20 16:05:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (36, 8, 'CLIENTE', 'Sou iniciante e ainda não toco guitarra, queria algo simples.', NULL, '2026-10-20 16:04:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (37, 8, 'ASSISTENTE', 'A Gibson SG Standard (R$ 5.600,00) é uma guitarra profissional, excelente para rock.', NULL, '2026-10-20 16:03:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (38, 8, 'CLIENTE', 'Qual guitarra você me indica?', NULL, '2026-10-20 16:02:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (39, 8, 'ASSISTENTE', 'Não. A Scarlett Solo tem só uma entrada de microfone. Para gravar dois microfones ao mesmo tempo, você precisa de uma interface com mais entradas: a Focusrite Scarlett 2i2 (R$ 1.260,00) tem duas, e a Behringer UMC404HD (R$ 980,00) tem quatro.', NULL, '2026-10-20 16:01:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (40, 8, 'CLIENTE', 'A Scarlett Solo dá conta de gravar dois microfones?', NULL, '2026-10-20 16:00:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (41, 9, 'ASSISTENTE', 'O Roland Juno-DS61 (R$ 4.200,00) é um sintetizador completo para produção, mas passa do seu orçamento de R$ 3.000,00. Dentro do orçamento, o Yamaha P-45 (R$ 2.940,00) tem 88 teclas com ação de martelo, ideal se você quer estudar piano, e o Casio CT-S300 (R$ 840,00) tem 61 teclas sensíveis ao toque e também funciona como controlador USB. Como você está começando, o CT-S300 tem o melhor custo-benefício.', NULL, '2026-10-07 14:23:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (42, 9, 'CLIENTE', 'Quero também um teclado de verdade, com mais teclas.', NULL, '2026-10-07 14:22:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (43, 9, 'ASSISTENTE', 'Pelo seu histórico, você já tem o controlador MIDI Arturia MiniLab 3, a interface Focusrite Scarlett Solo e o fone Audio-Technica ATH-M50x, que formam o básico de um home studio. Para começar a gravar voz, o próximo item é um microfone condensador: o Audio-Technica AT2020 (R$ 700,00) funciona direto na sua Scarlett Solo, que tem phantom power de 48 V.', NULL, '2026-10-07 14:21:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (44, 9, 'CLIENTE', 'Oi, comecei a produzir música eletrônica em casa. O que falta no meu setup?', NULL, '2026-10-07 14:20:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (45, 10, 'ASSISTENTE', 'Depende do quanto você toca, mas uma referência comum é trocar a cada 3 a 6 meses, ou quando o som ficar abafado e sem brilho. Você comprou as Cordas de Baixo D''Addario EXL170 (R$ 154,00) em março; se toca com frequência, já está na hora. Limpar as cordas depois de tocar ajuda a durarem mais.', NULL, '2026-11-07 18:01:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (46, 10, 'CLIENTE', 'Quando devo trocar as cordas do baixo?', NULL, '2026-11-07 18:00:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (47, 11, 'ASSISTENTE', 'Você tem razão: o DS-1 foi feito para guitarra e corta muitos graves no baixo. No momento não temos pedais específicos para baixo no catálogo. Para seu estilo, investir no Ibanez GSR200 (R$ 1.260,00), com equalizador ativo, muda mais o timbre do que um pedal de guitarra.', NULL, '2026-10-25 19:33:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (48, 11, 'CLIENTE', 'Distorção para baixo? Esse não é para guitarra?', NULL, '2026-10-25 19:32:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (49, 11, 'ASSISTENTE', 'O Boss DS-1 Distortion (R$ 700,00) é um dos pedais mais vendidos da loja.', NULL, '2026-10-25 19:31:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (50, 11, 'CLIENTE', 'Qual pedal vocês têm para baixo?', NULL, '2026-10-25 19:30:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (51, 12, 'ASSISTENTE', 'Funciona. O Ampeg Rocket Bass RB-108 que você comprou é um amplificador de baixo e aceita qualquer baixo elétrico pela entrada P10. Com o GSR200, use o equalizador do próprio baixo para dar mais presença ao slap.', NULL, '2026-10-09 20:03:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (52, 12, 'CLIENTE', 'Ele funciona com o meu amplificador?', NULL, '2026-10-09 20:02:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (53, 12, 'ASSISTENTE', 'Hoje você tem o Squier Affinity Precision Bass PJ. Dentro do seu orçamento de R$ 2.000,00, o Ibanez GSR200 (R$ 1.260,00) tem braço mais fino e equalizador ativo de graves, ótimo para o slap do funk. Ele soa mais moderno que o Precision, que tem um timbre mais clássico.', NULL, '2026-10-09 20:01:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (54, 12, 'CLIENTE', 'Estou pensando em trocar meu baixo.', NULL, '2026-10-09 20:00:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (55, 13, 'ASSISTENTE', 'Claro. Cordas de nylon novas esticam bastante nos primeiros dias, então é normal desafinar até elas assentarem. Afine com o seu Snark ST-8 sempre antes de tocar e evite deixar o violão perto de janelas ou do ar-condicionado, porque a variação de temperatura também desafina. Se continuar depois de uma semana, vale trocar o Encordoamento Nylon D''Addario EJ45 (R$ 70,00).', NULL, '2026-11-03 17:48:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (56, 13, 'CLIENTE', 'Não quero trocar de violão, quero resolver o problema.', NULL, '2026-11-03 17:47:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (57, 13, 'ASSISTENTE', 'Recomendo trocar por um violão melhor, como o Takamine GD11M-NS (R$ 1.540,00).', NULL, '2026-11-03 17:46:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (58, 13, 'CLIENTE', 'Meu violão fica desafinado rápido', NULL, '2026-11-03 17:45:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (59, 14, 'ASSISTENTE', 'Depende do estilo. O violão de nylon, como o seu C40, tem som mais suave e é o mais usado na MPB e na bossa nova. O de aço, como o Takamine GD11M-NS (R$ 1.540,00), tem som mais brilhante, comum no pop e no folk, mas as cordas são mais duras para quem está começando e ele passa do seu orçamento. Para o seu caso, eu continuaria no nylon por enquanto.', NULL, '2026-10-12 15:03:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (60, 14, 'CLIENTE', 'Vale a pena um violão de aço?', NULL, '2026-10-12 15:02:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (61, 14, 'ASSISTENTE', 'Parabéns pelo Violão Yamaha C40! Você já tem o Afinador Snark ST-8 e o Encordoamento Nylon D''Addario EJ45. Para a bossa nova, um item que ajuda muito é o Capotraste Dunlop Trigger (R$ 98,00): ele permite tocar a mesma música em outro tom sem mudar os acordes, o que facilita acompanhar a voz.', NULL, '2026-10-12 15:01:00-03');
INSERT INTO public.mensagem_chat (id, conversa_id, autor, texto, modelo_ia_id, criado_em) VALUES (62, 14, 'CLIENTE', 'Comprei meu primeiro violão. O que mais preciso?', NULL, '2026-10-12 15:00:00-03');


--
-- Data for Name: feedback_resposta; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (1, 1, 2, 'UTIL', '2026-10-14 11:03:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (2, 3, 2, 'UTIL', '2026-10-14 11:01:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (3, 5, 3, 'UTIL', '2026-10-22 22:15:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (4, 7, 3, 'NAO_UTIL', '2026-10-22 22:13:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (5, 9, 3, 'UTIL', '2026-10-22 22:11:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (6, 11, 7, 'UTIL', '2026-11-10 20:18:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (7, 13, 7, 'NAO_UTIL', '2026-11-10 20:16:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (8, 15, 7, 'UTIL', '2026-11-02 18:43:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (9, 17, 7, 'UTIL', '2026-11-02 18:41:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (10, 19, 7, 'UTIL', '2026-10-18 21:05:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (11, 21, 7, 'NAO_UTIL', '2026-10-18 21:03:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (12, 23, 7, 'UTIL', '2026-10-18 21:01:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (13, 25, 7, 'UTIL', '2026-10-05 19:13:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (14, 27, 7, 'UTIL', '2026-10-05 19:11:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (15, 29, 6, 'UTIL', '2026-11-05 10:35:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (16, 31, 6, 'NAO_UTIL', '2026-11-05 10:33:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (17, 33, 6, 'UTIL', '2026-11-05 10:31:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (18, 35, 6, 'UTIL', '2026-10-20 16:05:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (19, 37, 6, 'NAO_UTIL', '2026-10-20 16:03:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (20, 39, 6, 'UTIL', '2026-10-20 16:01:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (21, 41, 6, 'UTIL', '2026-10-07 14:23:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (22, 43, 6, 'UTIL', '2026-10-07 14:21:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (23, 45, 8, 'UTIL', '2026-11-07 18:01:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (24, 47, 8, 'UTIL', '2026-10-25 19:33:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (25, 49, 8, 'NAO_UTIL', '2026-10-25 19:31:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (26, 51, 8, 'UTIL', '2026-10-09 20:03:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (27, 53, 8, 'UTIL', '2026-10-09 20:01:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (28, 55, 5, 'UTIL', '2026-11-03 17:48:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (29, 57, 5, 'NAO_UTIL', '2026-11-03 17:46:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (30, 59, 5, 'UTIL', '2026-10-12 15:03:30-03', NULL);
INSERT INTO public.feedback_resposta (id, mensagem_id, cliente_id, avaliacao, criado_em, atualizado_em) VALUES (31, 61, 5, 'UTIL', '2026-10-12 15:01:30-03', NULL);


--
-- Data for Name: flyway_schema_history; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (1, '1', 'create usuario', 'SQL', 'V1__create_usuario.sql', 1349457416, 'gakki', '2026-12-02 13:29:44.989638', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (2, '2', 'create cliente', 'SQL', 'V2__create_cliente.sql', -1966229173, 'gakki', '2026-12-02 13:29:44.990397', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (3, '3', 'create bandeira', 'SQL', 'V3__create_bandeira.sql', -416776235, 'gakki', '2026-12-02 13:29:44.990731', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (4, '4', 'create endereco', 'SQL', 'V4__create_endereco.sql', 786969658, 'gakki', '2026-12-02 13:29:44.991159', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (5, '5', 'create cartao', 'SQL', 'V5__create_cartao.sql', -315705027, 'gakki', '2026-12-02 13:29:44.991776', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (6, '6', 'create dominio vendas', 'SQL', 'V6__create_dominio_vendas.sql', 1662363769, 'gakki', '2026-12-02 13:29:44.992311', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (7, '7', 'create instrumento', 'SQL', 'V7__create_instrumento.sql', -2124981092, 'gakki', '2026-12-02 13:29:44.992726', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (8, '8', 'create item estoque', 'SQL', 'V8__create_item_estoque.sql', -399664612, 'gakki', '2026-12-02 13:29:44.993139', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (9, '9', 'create carrinho', 'SQL', 'V9__create_carrinho.sql', -1868705354, 'gakki', '2026-12-02 13:29:44.993552', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (10, '10', 'create pedido', 'SQL', 'V10__create_pedido.sql', -1157911221, 'gakki', '2026-12-02 13:29:44.994127', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (11, '11', 'create cupom', 'SQL', 'V11__create_cupom.sql', 1089957361, 'gakki', '2026-12-02 13:29:44.994503', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (12, '12', 'create pagamento', 'SQL', 'V12__create_pagamento.sql', -26533018, 'gakki', '2026-12-02 13:29:44.99495', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (13, '13', 'create log transacao', 'SQL', 'V13__create_log_transacao.sql', -846460091, 'gakki', '2026-12-02 13:29:44.995399', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (14, '14', 'create seq codigo cupom', 'SQL', 'V14__create_seq_codigo_cupom.sql', -538619897, 'gakki', '2026-12-02 13:29:44.995709', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (15, '15', 'create troca', 'SQL', 'V15__create_troca.sql', 1692060943, 'gakki', '2026-12-02 13:29:44.996071', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (16, '16', 'bloqueio carrinho', 'SQL', 'V16__bloqueio_carrinho.sql', 79151072, 'gakki', '2026-12-02 13:29:44.996459', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (17, '17', 'indices analise vendas', 'SQL', 'V17__indices_analise_vendas.sql', 1198910534, 'gakki', '2026-12-02 13:29:44.996741', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (18, '18', 'chatbot recomendacao', 'SQL', 'V18__chatbot_recomendacao.sql', 1370778449, 'gakki', '2026-12-02 13:29:44.997005', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (19, '19', 'troca negada', 'SQL', 'V19__troca_negada.sql', -1560060299, 'gakki', '2026-12-02 13:29:44.997245', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (20, '999', 'seed dev', 'SQL', 'V999__seed_dev.sql', -1957744674, 'gakki', '2026-12-02 13:29:44.997479', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (21, '1000', 'seed historico vendas', 'SQL', 'V1000__seed_historico_vendas.sql', 620994588, 'gakki', '2026-12-02 13:29:44.997728', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (22, '1001', 'seed historico vendas desde 2025', 'SQL', 'V1001__seed_historico_vendas_desde_2025.sql', 758639372, 'gakki', '2026-12-02 13:29:44.998341', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (23, '1002', 'seed chatbot recomendacao', 'SQL', 'V1002__seed_chatbot_recomendacao.sql', 3139531, 'gakki', '2026-12-02 13:29:45.000719', 0, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (24, '20', 'cadastro instrumento', 'SQL', 'V20__cadastro_instrumento.sql', 578185288, 'gakki', '2026-12-04 18:59:37.743005', 60, true);
INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (25, '1003', 'seed cadastro instrumento', 'SQL', 'V1003__seed_cadastro_instrumento.sql', 1816064256, 'gakki', '2026-12-04 18:59:37.743005', 80, true);


--
-- Data for Name: fornecedor; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.fornecedor (id, nome) VALUES (1, 'Distribuidora Musical Brasil');


--
-- Data for Name: historico_status_instrumento; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.historico_status_instrumento (id, instrumento_id, tipo, categoria, justificativa, automatica, usuario_email, criado_em) VALUES (1, 36, 'INATIVACAO', 'DESCONTINUADO', 'Modelo descontinuado pela Boss; o fornecedor não tem mais reposição.', false, 'admin@gakkistore.com', '2025-09-15 14:30:00-03');


--
-- Data for Name: instrumento_categoria; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (1, 1);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (2, 2);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (3, 3);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (4, 4);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (5, 5);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (5, 1);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (6, 1);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (20, 1);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (19, 1);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (18, 1);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (15, 1);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (25, 2);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (24, 2);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (23, 2);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (8, 2);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (16, 3);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (11, 3);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (10, 3);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (26, 4);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (13, 4);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (34, 5);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (33, 5);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (32, 5);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (31, 5);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (30, 5);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (29, 5);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (28, 5);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (27, 5);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (33, 6);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (30, 6);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (21, 6);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (9, 6);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (34, 7);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (22, 7);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (17, 7);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (14, 7);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (22, 8);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (12, 8);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (7, 8);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (36, 3);
INSERT INTO public.instrumento_categoria (instrumento_id, categoria_id) VALUES (35, 5);


--
-- Data for Name: item_carrinho; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: item_estoque; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (1, 1, 1, 5, 1000.00, '2026-09-01', '2026-12-02 13:29:18.710368-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (2, 2, 1, 3, 2000.00, '2026-09-01', '2026-12-02 13:29:18.710368-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (3, 3, 1, 8, 500.00, '2026-09-01', '2026-12-02 13:29:18.710368-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (4, 4, 1, 2, 900.00, '2026-09-01', '2026-12-02 13:29:18.710368-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (5, 5, 1, 50, 25.00, '2026-09-01', '2026-12-02 13:29:18.710368-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (6, 7, 1, 6, 450.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (7, 8, 1, 3, 2100.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (8, 9, 1, 10, 400.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (9, 10, 1, 4, 800.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (10, 11, 1, 6, 550.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (11, 12, 1, 4, 1200.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (12, 13, 1, 6, 600.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (13, 14, 1, 5, 850.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (14, 15, 1, 6, 700.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (15, 16, 1, 5, 600.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (16, 17, 1, 4, 900.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (17, 18, 1, 4, 1300.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (18, 19, 1, 3, 1600.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (19, 20, 1, 2, 4000.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (20, 21, 1, 4, 1100.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (21, 22, 1, 4, 700.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (22, 23, 1, 7, 600.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (23, 24, 1, 2, 3000.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (24, 25, 1, 5, 700.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (25, 26, 1, 4, 700.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (26, 27, 1, 5, 750.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (27, 28, 1, 5, 500.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (28, 29, 1, 30, 35.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (29, 30, 1, 15, 70.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (30, 31, 1, 40, 30.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (31, 32, 1, 20, 60.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (32, 33, 1, 20, 50.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');
INSERT INTO public.item_estoque (id, instrumento_id, fornecedor_id, quantidade, valor_custo, data_entrada, criado_em) VALUES (33, 34, 1, 15, 110.00, '2026-09-01', '2026-12-02 13:29:18.887778-03');


--
-- Data for Name: item_pedido; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (1, 1, 2, 'Teclado Yamaha MX61', 1, 2800.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (2, 2, 4, 'Interface Focusrite Scarlett 2i2', 1, 1260.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (3, 3, 5, 'Jogo de Cordas Elixir Nanoweb .010', 5, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (4, 4, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (5, 4, 2, 'Teclado Yamaha MX61', 1, 2800.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (6, 5, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (7, 6, 4, 'Interface Focusrite Scarlett 2i2', 1, 1260.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (8, 7, 5, 'Jogo de Cordas Elixir Nanoweb .010', 3, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (9, 7, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (10, 8, 2, 'Teclado Yamaha MX61', 1, 2800.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (11, 9, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (12, 10, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (13, 11, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (14, 11, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (15, 12, 4, 'Interface Focusrite Scarlett 2i2', 1, 1260.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (16, 13, 1, 'Guitarra Fender Player Stratocaster', 2, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (17, 14, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (18, 15, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (19, 16, 2, 'Teclado Yamaha MX61', 1, 2800.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (20, 17, 3, 'Pedal Boss DS-1 Distortion', 2, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (21, 18, 4, 'Interface Focusrite Scarlett 2i2', 1, 1260.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (22, 19, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (23, 20, 5, 'Jogo de Cordas Elixir Nanoweb .010', 1, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (24, 20, 6, 'Guitarra Fender Telecaster Vintage II', 1, 1680.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (25, 21, 5, 'Jogo de Cordas Elixir Nanoweb .010', 2, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (26, 21, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (27, 22, 5, 'Jogo de Cordas Elixir Nanoweb .010', 2, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (28, 22, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (29, 23, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (30, 23, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (31, 24, 5, 'Jogo de Cordas Elixir Nanoweb .010', 1, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (32, 24, 6, 'Guitarra Fender Telecaster Vintage II', 1, 1680.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (33, 25, 5, 'Jogo de Cordas Elixir Nanoweb .010', 3, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (34, 26, 3, 'Pedal Boss DS-1 Distortion', 2, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (35, 27, 2, 'Teclado Yamaha MX61', 1, 2800.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (36, 28, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (37, 29, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (38, 30, 5, 'Jogo de Cordas Elixir Nanoweb .010', 2, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (39, 30, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (40, 31, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (41, 32, 5, 'Jogo de Cordas Elixir Nanoweb .010', 2, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (42, 32, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (43, 33, 6, 'Guitarra Fender Telecaster Vintage II', 1, 1680.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (44, 34, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (45, 35, 4, 'Interface Focusrite Scarlett 2i2', 1, 1260.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (46, 36, 6, 'Guitarra Fender Telecaster Vintage II', 1, 1680.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (47, 37, 5, 'Jogo de Cordas Elixir Nanoweb .010', 2, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (48, 37, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (49, 38, 5, 'Jogo de Cordas Elixir Nanoweb .010', 2, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (50, 38, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (51, 39, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (52, 40, 2, 'Teclado Yamaha MX61', 1, 2800.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (53, 40, 4, 'Interface Focusrite Scarlett 2i2', 1, 1260.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (54, 41, 2, 'Teclado Yamaha MX61', 1, 2800.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (55, 42, 3, 'Pedal Boss DS-1 Distortion', 2, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (56, 43, 5, 'Jogo de Cordas Elixir Nanoweb .010', 3, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (57, 44, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (58, 45, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (59, 46, 5, 'Jogo de Cordas Elixir Nanoweb .010', 2, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (60, 46, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (61, 47, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (62, 48, 2, 'Teclado Yamaha MX61', 1, 2800.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (63, 48, 4, 'Interface Focusrite Scarlett 2i2', 1, 1260.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (64, 49, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (65, 50, 2, 'Teclado Yamaha MX61', 1, 2800.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (66, 51, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (67, 51, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (68, 52, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (69, 52, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (70, 53, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (71, 54, 4, 'Interface Focusrite Scarlett 2i2', 1, 1260.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (72, 55, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (73, 55, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (74, 56, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (75, 57, 5, 'Jogo de Cordas Elixir Nanoweb .010', 5, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (76, 58, 2, 'Teclado Yamaha MX61', 1, 2800.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (77, 59, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (78, 60, 5, 'Jogo de Cordas Elixir Nanoweb .010', 5, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (79, 61, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (80, 61, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (81, 62, 5, 'Jogo de Cordas Elixir Nanoweb .010', 3, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (82, 63, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (83, 64, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (84, 65, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (85, 66, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (86, 67, 5, 'Jogo de Cordas Elixir Nanoweb .010', 2, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (87, 67, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (88, 68, 6, 'Guitarra Fender Telecaster Vintage II', 1, 1680.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (89, 69, 4, 'Interface Focusrite Scarlett 2i2', 1, 1260.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (90, 70, 5, 'Jogo de Cordas Elixir Nanoweb .010', 2, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (91, 70, 1, 'Guitarra Fender Player Stratocaster', 1, 1400.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (92, 71, 4, 'Interface Focusrite Scarlett 2i2', 1, 1260.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (93, 72, 2, 'Teclado Yamaha MX61', 1, 2800.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (94, 73, 4, 'Interface Focusrite Scarlett 2i2', 1, 1260.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (95, 74, 11, 'Pedal Boss BD-2 Blues Driver', 1, 770.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (96, 74, 5, 'Jogo de Cordas Elixir Nanoweb .010', 1, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (97, 75, 31, 'Palhetas Dunlop Tortex (12 unidades)', 1, 42.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (98, 75, 3, 'Pedal Boss DS-1 Distortion', 1, 700.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (99, 76, 29, 'Cabo P10 Santo Angelo 3 m', 1, 49.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (100, 76, 7, 'Amplificador Fender Frontman 20G', 1, 630.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (101, 77, 15, 'Guitarra Squier Affinity Stratocaster', 1, 980.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (102, 77, 5, 'Jogo de Cordas Elixir Nanoweb .010', 2, 35.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (103, 78, 27, 'Fone de Ouvido Audio-Technica ATH-M50x', 1, 1050.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (104, 79, 13, 'Interface Focusrite Scarlett Solo', 1, 840.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (105, 80, 25, 'Controlador MIDI Arturia MiniLab 3', 1, 980.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (106, 81, 34, 'Cordas de Baixo D''Addario EXL170', 1, 154.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (107, 82, 22, 'Amplificador Ampeg Rocket Bass RB-108', 1, 980.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (108, 83, 29, 'Cabo P10 Santo Angelo 3 m', 1, 49.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (109, 83, 14, 'Baixo Squier Affinity Precision Bass PJ', 1, 1190.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (110, 84, 33, 'Encordoamento Nylon D''Addario EJ45', 1, 70.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (111, 85, 32, 'Afinador Snark ST-8', 1, 84.00, false);
INSERT INTO public.item_pedido (id, pedido_id, instrumento_id, instrumento_nome, quantidade, valor_unitario, em_troca) VALUES (112, 85, 9, 'Violão Yamaha C40', 1, 560.00, false);


--
-- Data for Name: item_retirado; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: troca; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: item_troca; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: log_transacao; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: notificacao; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: pagamento; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (1, 9, 3, NULL, 1415.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (2, 8, 3, NULL, 2815.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (3, 7, 3, NULL, 1535.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (4, 6, 3, NULL, 1275.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (5, 5, 3, NULL, 1415.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (6, 4, 3, NULL, 3520.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (7, 3, 3, NULL, 210.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (8, 2, 3, NULL, 1275.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (9, 1, 3, NULL, 2815.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (10, 17, 4, NULL, 1420.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (11, 16, 4, NULL, 2815.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (12, 15, 4, NULL, 715.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (13, 14, 4, NULL, 715.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (14, 13, 4, NULL, 2820.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (15, 12, 4, NULL, 1275.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (16, 11, 4, NULL, 2120.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (17, 10, 4, NULL, 715.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (18, 71, 3, NULL, 1275.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (19, 67, 3, NULL, 1495.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (20, 66, 3, NULL, 715.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (21, 60, 3, NULL, 210.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (22, 59, 3, NULL, 1415.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (23, 57, 3, NULL, 210.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (24, 56, 3, NULL, 1415.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (25, 55, 3, NULL, 2120.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (26, 53, 3, NULL, 1415.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (27, 52, 3, NULL, 2120.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (28, 51, 3, NULL, 2120.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (29, 49, 3, NULL, 1415.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (30, 48, 3, NULL, 4080.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (31, 46, 3, NULL, 1495.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (32, 45, 3, NULL, 715.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (33, 41, 3, NULL, 2815.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (34, 38, 3, NULL, 1495.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (35, 35, 3, NULL, 1275.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (36, 34, 3, NULL, 1415.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (37, 33, 3, NULL, 1695.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (38, 32, 3, NULL, 1495.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (39, 30, 3, NULL, 1495.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (40, 27, 3, NULL, 2815.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (41, 26, 3, NULL, 1420.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (42, 24, 3, NULL, 1735.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (43, 21, 3, NULL, 1495.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (44, 20, 3, NULL, 1735.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (45, 73, 4, NULL, 1275.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (46, 72, 4, NULL, 2815.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (47, 70, 4, NULL, 1495.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (48, 69, 4, NULL, 1275.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (49, 68, 4, NULL, 1695.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (50, 65, 4, NULL, 715.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (51, 64, 4, NULL, 1415.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (52, 63, 4, NULL, 715.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (53, 62, 4, NULL, 130.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (54, 61, 4, NULL, 2120.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (55, 58, 4, NULL, 2815.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (56, 54, 4, NULL, 1275.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (57, 50, 4, NULL, 2815.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (58, 47, 4, NULL, 1415.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (59, 44, 4, NULL, 715.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (60, 43, 4, NULL, 130.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (61, 42, 4, NULL, 1420.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (62, 40, 4, NULL, 4080.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (63, 39, 4, NULL, 715.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (64, 37, 4, NULL, 1495.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (65, 36, 4, NULL, 1695.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (66, 31, 4, NULL, 715.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (67, 29, 4, NULL, 715.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (68, 28, 4, NULL, 1415.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (69, 25, 4, NULL, 130.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (70, 23, 4, NULL, 2120.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (71, 22, 4, NULL, 1495.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (72, 19, 4, NULL, 1415.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (73, 18, 4, NULL, 1275.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (74, 85, 5, NULL, 664.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (75, 84, 5, NULL, 85.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (76, 80, 6, NULL, 995.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (77, 79, 6, NULL, 855.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (78, 78, 6, NULL, 1065.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (79, 77, 7, NULL, 1075.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (80, 76, 7, NULL, 699.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (81, 75, 7, NULL, 762.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (82, 74, 7, NULL, 825.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (83, 83, 8, NULL, 1259.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (84, 82, 8, NULL, 995.00);
INSERT INTO public.pagamento (id, pedido_id, cartao_id, cupom_id, valor) VALUES (85, 81, 8, NULL, 169.00);


--
-- Data for Name: preferencia_cliente; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.preferencia_cliente (id, cliente_id, nivel, orcamento_maximo, observacoes, criado_em, atualizado_em) VALUES (1, 7, 'INTERMEDIARIO', 2500.00, 'Toco em uma banda de blues rock aos fins de semana.', '2026-10-01 10:00:00-03', NULL);
INSERT INTO public.preferencia_cliente (id, cliente_id, nivel, orcamento_maximo, observacoes, criado_em, atualizado_em) VALUES (2, 6, 'INICIANTE', 3000.00, 'Produzo música eletrônica em casa e quero começar a gravar voz.', '2026-10-01 10:00:00-03', NULL);
INSERT INTO public.preferencia_cliente (id, cliente_id, nivel, orcamento_maximo, observacoes, criado_em, atualizado_em) VALUES (3, 8, 'INTERMEDIARIO', 2000.00, 'Toco baixo com slap em uma banda de funk.', '2026-10-01 10:00:00-03', NULL);
INSERT INTO public.preferencia_cliente (id, cliente_id, nivel, orcamento_maximo, observacoes, criado_em, atualizado_em) VALUES (4, 5, 'INICIANTE', 1000.00, 'Quero aprender a tocar bossa nova no violão.', '2026-10-01 10:00:00-03', NULL);


--
-- Data for Name: preferencia_cliente_categoria; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.preferencia_cliente_categoria (preferencia_id, categoria_id) VALUES (1, 1);
INSERT INTO public.preferencia_cliente_categoria (preferencia_id, categoria_id) VALUES (2, 2);
INSERT INTO public.preferencia_cliente_categoria (preferencia_id, categoria_id) VALUES (1, 3);
INSERT INTO public.preferencia_cliente_categoria (preferencia_id, categoria_id) VALUES (2, 4);
INSERT INTO public.preferencia_cliente_categoria (preferencia_id, categoria_id) VALUES (4, 5);
INSERT INTO public.preferencia_cliente_categoria (preferencia_id, categoria_id) VALUES (2, 5);
INSERT INTO public.preferencia_cliente_categoria (preferencia_id, categoria_id) VALUES (4, 6);
INSERT INTO public.preferencia_cliente_categoria (preferencia_id, categoria_id) VALUES (3, 7);
INSERT INTO public.preferencia_cliente_categoria (preferencia_id, categoria_id) VALUES (3, 8);
INSERT INTO public.preferencia_cliente_categoria (preferencia_id, categoria_id) VALUES (1, 8);


--
-- Data for Name: preferencia_cliente_estilo; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.preferencia_cliente_estilo (preferencia_id, estilo) VALUES (1, 'BLUES');
INSERT INTO public.preferencia_cliente_estilo (preferencia_id, estilo) VALUES (1, 'ROCK');
INSERT INTO public.preferencia_cliente_estilo (preferencia_id, estilo) VALUES (2, 'POP');
INSERT INTO public.preferencia_cliente_estilo (preferencia_id, estilo) VALUES (2, 'ELETRONICA');
INSERT INTO public.preferencia_cliente_estilo (preferencia_id, estilo) VALUES (3, 'ROCK');
INSERT INTO public.preferencia_cliente_estilo (preferencia_id, estilo) VALUES (3, 'FUNK');
INSERT INTO public.preferencia_cliente_estilo (preferencia_id, estilo) VALUES (4, 'MPB');


--
-- Name: autorizacao_preco_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.autorizacao_preco_id_seq', 1, false);


--
-- Name: bandeira_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.bandeira_id_seq', 6, true);


--
-- Name: carrinho_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.carrinho_id_seq', 1, false);


--
-- Name: cartao_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cartao_id_seq', 8, true);


--
-- Name: categoria_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.categoria_id_seq', 8, true);


--
-- Name: cliente_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cliente_id_seq', 8, true);


--
-- Name: conversa_chat_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.conversa_chat_id_seq', 14, true);


--
-- Name: cupom_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cupom_id_seq', 4, true);


--
-- Name: endereco_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.endereco_id_seq', 9, true);


--
-- Name: fabricante_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.fabricante_id_seq', 20, true);


--
-- Name: feedback_resposta_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.feedback_resposta_id_seq', 31, true);


--
-- Name: fornecedor_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.fornecedor_id_seq', 1, true);


--
-- Name: grupo_precificacao_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.grupo_precificacao_id_seq', 3, true);


--
-- Name: historico_status_instrumento_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.historico_status_instrumento_id_seq', 1, true);


--
-- Name: instrumento_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.instrumento_id_seq', 36, true);


--
-- Name: item_carrinho_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.item_carrinho_id_seq', 1, false);


--
-- Name: item_estoque_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.item_estoque_id_seq', 33, true);


--
-- Name: item_pedido_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.item_pedido_id_seq', 112, true);


--
-- Name: item_retirado_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.item_retirado_id_seq', 1, false);


--
-- Name: item_troca_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.item_troca_id_seq', 1, false);


--
-- Name: log_transacao_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.log_transacao_id_seq', 1, false);


--
-- Name: mensagem_chat_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.mensagem_chat_id_seq', 62, true);


--
-- Name: modelo_ia_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.modelo_ia_id_seq', 1, false);


--
-- Name: notificacao_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.notificacao_id_seq', 1, false);


--
-- Name: pagamento_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pagamento_id_seq', 85, true);


--
-- Name: pedido_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pedido_id_seq', 85, true);


--
-- Name: preferencia_cliente_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.preferencia_cliente_id_seq', 4, true);


--
-- Name: seq_codigo_cliente; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.seq_codigo_cliente', 8, true);


--
-- Name: seq_codigo_cupom; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.seq_codigo_cupom', 1000, false);


--
-- Name: seq_codigo_instrumento; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.seq_codigo_instrumento', 36, true);


--
-- Name: seq_numero_pedido; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.seq_numero_pedido', 1, false);


--
-- Name: seq_numero_troca; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.seq_numero_troca', 1, false);


--
-- Name: troca_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.troca_id_seq', 1, false);


--
-- Name: usuario_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.usuario_id_seq', 10, true);


--
-- PostgreSQL database dump complete
--


