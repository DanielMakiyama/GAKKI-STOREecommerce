-- Parcelamento no cartão de crédito: sem juros, de 1 a 10 parcelas.
--
-- A coluna fica na linha de pagamento, e não no pedido: uma compra pode
-- somar vários cartões (RN0034) e cada um tem as suas parcelas. As linhas
-- que já existem (seeds e pedidos anteriores) eram todas à vista, daí o
-- DEFAULT 1.
--
-- A parcela mínima de R$ 10,00 depende do valor da linha e fica no
-- service (Parcelamento), como o piso por cartão da RN0034. O banco
-- garante só o que é estrutural: a faixa de 1 a 10 e que cupom, abatido
-- de uma vez, é sempre à vista.

ALTER TABLE pagamento
    ADD COLUMN parcelas INTEGER NOT NULL DEFAULT 1;

ALTER TABLE pagamento
    ADD CONSTRAINT ck_pagamento_parcelas CHECK (parcelas BETWEEN 1 AND 10),
    ADD CONSTRAINT ck_pagamento_parcelas_so_cartao CHECK (cartao_id IS NOT NULL OR parcelas = 1);

COMMENT ON COLUMN pagamento.parcelas IS 'Parcelas sem juros da linha de cartão (1 = à vista); linha de cupom é sempre 1';
