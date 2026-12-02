-- Negativa do pedido de troca (extensão da RF0042).
--
-- A V15 registrou que o DRS só descreve o caminho da autorização e não
-- prevê estado de recusa. O roteiro da entrega final (seção 6.4) pede
-- explicitamente que o sistema permita "aprovar ou negar" a troca, então
-- a lacuna é fechada aqui, como extensão da RF0042, e não por edição da
-- V15: migration aplicada não se altera, o Flyway recusaria o checksum.
--
-- Decisões:
--   * só uma troca EM_TROCA pode ser negada — depois de autorizada, o
--     cliente já foi instruído a enviar os itens (RN0046);
--   * a negativa exige motivo, que vai para o cliente na notificação;
--   * TROCA_NEGADA é estado final; os itens voltam a ficar disponíveis
--     para uma nova solicitação, enquanto o pedido estiver ENTREGUE.
--
-- O status do pedido não ganha valor novo: numa troca da compra inteira
-- ele volta de EM_TROCA para ENTREGUE, que é o estado real da compra.

ALTER TABLE troca DROP CONSTRAINT ck_troca_status;

ALTER TABLE troca ADD CONSTRAINT ck_troca_status
    CHECK (status IN ('EM_TROCA', 'TROCA_AUTORIZADA', 'TROCADO', 'TROCA_NEGADA'));

-- 180 caracteres porque o motivo é repetido na notificação, cuja
-- mensagem tem limite de 255 (V15) e já carrega o texto fixo e o número.
ALTER TABLE troca ADD COLUMN motivo_negativa VARCHAR(180);

-- Motivo existe se, e somente se, a troca foi negada. Garante no banco
-- o que o service garante na aplicação: não há negativa sem motivo, nem
-- motivo esquecido numa troca autorizada.
ALTER TABLE troca ADD CONSTRAINT ck_troca_negativa CHECK (
    (status = 'TROCA_NEGADA' AND motivo_negativa IS NOT NULL AND btrim(motivo_negativa) <> '')
    OR (status <> 'TROCA_NEGADA' AND motivo_negativa IS NULL)
);

COMMENT ON COLUMN troca.motivo_negativa IS 'Motivo informado pelo administrador ao negar a troca; nulo nos demais estados';
