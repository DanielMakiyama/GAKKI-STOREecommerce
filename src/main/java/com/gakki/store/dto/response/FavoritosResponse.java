package com.gakki.store.dto.response;

import java.util.List;

// Ids dos instrumentos que o cliente curtiu, do mais recente para o mais antigo.
// A tela busca os dados de cada um no catálogo.
public record FavoritosResponse(List<Long> instrumentoIds) {
}
