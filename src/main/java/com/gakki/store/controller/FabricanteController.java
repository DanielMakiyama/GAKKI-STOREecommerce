package com.gakki.store.controller;

import com.gakki.store.dto.response.FabricanteResponse;
import com.gakki.store.service.CadastroInstrumentoService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

// Fabricantes cadastrados — o formulário de instrumento (RF0011) e os
// filtros do catálogo. Público como /categorias: lista pequena e fechada.
@RestController
@RequestMapping("/fabricantes")
@RequiredArgsConstructor
public class FabricanteController {

    private final CadastroInstrumentoService cadastroInstrumentoService;

    @GetMapping
    public ResponseEntity<List<FabricanteResponse>> listar() {
        return ResponseEntity.ok(cadastroInstrumentoService.fabricantes());
    }
}
