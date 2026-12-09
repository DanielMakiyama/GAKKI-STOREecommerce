package com.gakki.store.controller;

import com.gakki.store.dto.response.FavoritosResponse;
import com.gakki.store.security.UsuarioAutenticado;
import com.gakki.store.service.FavoritoService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

// Favoritos do cliente autenticado. PUT e DELETE são idempotentes: o
// resultado final é o mesmo se a chamada chegar uma ou duas vezes.
@RestController
@RequestMapping("/clientes/me/favoritos")
@RequiredArgsConstructor
public class FavoritoController {

    private final FavoritoService favoritoService;

    @GetMapping
    public ResponseEntity<FavoritosResponse> listar(
            @AuthenticationPrincipal UsuarioAutenticado usuario) {
        return ResponseEntity.ok(favoritoService.listar(usuario.getUsername()));
    }

    @PutMapping("/{instrumentoId}")
    public ResponseEntity<Void> favoritar(
            @AuthenticationPrincipal UsuarioAutenticado usuario,
            @PathVariable Long instrumentoId) {

        favoritoService.favoritar(usuario.getUsername(), instrumentoId);
        return ResponseEntity.noContent().build();
    }

    @DeleteMapping("/{instrumentoId}")
    public ResponseEntity<Void> desfavoritar(
            @AuthenticationPrincipal UsuarioAutenticado usuario,
            @PathVariable Long instrumentoId) {

        favoritoService.desfavoritar(usuario.getUsername(), instrumentoId);
        return ResponseEntity.noContent().build();
    }
}
