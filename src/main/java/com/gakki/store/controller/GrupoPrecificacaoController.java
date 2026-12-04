package com.gakki.store.controller;

import com.gakki.store.dto.response.GrupoPrecificacaoResponse;
import com.gakki.store.service.CadastroInstrumentoService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

// RN0013 — grupos de precificação ativos, para o cadastro de instrumento.
// Só o administrador: a margem é informação interna da loja.
@RestController
@RequestMapping("/grupos-precificacao")
@RequiredArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
public class GrupoPrecificacaoController {

    private final CadastroInstrumentoService cadastroInstrumentoService;

    @GetMapping
    public ResponseEntity<List<GrupoPrecificacaoResponse>> listar() {
        return ResponseEntity.ok(cadastroInstrumentoService.gruposDePrecificacao());
    }
}
