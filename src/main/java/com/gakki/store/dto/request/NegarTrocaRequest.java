package com.gakki.store.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

// Extensão da RF0042 - ao negar a troca, o administrador informa o motivo,
// que é gravado na troca e enviado ao cliente na notificação.
//
// 180 caracteres é o tamanho da coluna motivo_negativa (V19), pensado
// para caber na mensagem da notificação, limitada a 255.

public record NegarTrocaRequest(

        @NotBlank(message = "Informe o motivo da negativa da troca.")
        @Size(max = 180, message = "O motivo deve ter no máximo 180 caracteres.")
        String motivo) {
}
