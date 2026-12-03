package com.gakki.store.controller;

import com.gakki.store.dto.request.EntradaEstoqueRequest;
import com.gakki.store.dto.response.EntradaEstoqueResponse;
import com.gakki.store.service.EstoqueService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.support.ServletUriComponentsBuilder;

import java.net.URI;

// RF0051 e RF0052 — entrada de estoque, só para o administrador.
@RestController
@RequestMapping("/estoque/entradas")
@RequiredArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
public class EstoqueController {

    private final EstoqueService estoqueService;

    // 201 com Location do lote criado; a resposta já traz o estoque novo e
    // o valor de venda recalculado. Regra violada responde 400; instrumento
    // inexistente, 404.
    @PostMapping
    public ResponseEntity<EntradaEstoqueResponse> registrar(@Valid @RequestBody EntradaEstoqueRequest requisicao) {
        EntradaEstoqueResponse entrada = estoqueService.registrarEntrada(requisicao);
        URI local = ServletUriComponentsBuilder.fromCurrentRequest()
                .path("/{id}").buildAndExpand(entrada.id()).toUri();
        return ResponseEntity.created(local).body(entrada);
    }

    @GetMapping("/{id}")
    public ResponseEntity<EntradaEstoqueResponse> buscar(@PathVariable Long id) {
        return ResponseEntity.ok(estoqueService.buscarEntrada(id));
    }
}
