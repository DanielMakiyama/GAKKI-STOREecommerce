package com.gakki.store.controller;

import com.gakki.store.dto.request.AlterarInstrumentoRequest;
import com.gakki.store.dto.request.FiltroInstrumentoRequest;
import com.gakki.store.dto.request.InstrumentoRequest;
import com.gakki.store.dto.request.MudarStatusInstrumentoRequest;
import com.gakki.store.dto.response.CategoriaStatusResponse;
import com.gakki.store.dto.response.HistoricoStatusResponse;
import com.gakki.store.dto.response.InativacaoAutomaticaResponse;
import com.gakki.store.dto.response.InstrumentoAdminResponse;
import com.gakki.store.dto.response.InstrumentoResponse;
import com.gakki.store.dto.response.PaginaResponse;
import com.gakki.store.security.UsuarioAutenticado;
import com.gakki.store.service.CadastroInstrumentoService;
import com.gakki.store.service.InativacaoAutomaticaService;
import com.gakki.store.service.InstrumentoService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.support.ServletUriComponentsBuilder;

import java.net.URI;
import java.util.List;

// Catálogo de instrumentos.
//
// GET /instrumentos e GET /instrumentos/{id} são públicos: a vitrine é
// visível antes do login, como em qualquer e-commerce. Todo o resto é a
// manutenção do catálogo pelo administrador (RF0011 a RF0016), protegida
// por @PreAuthorize — o gerente de vendas também tem ROLE_ADMIN.

@RestController
@RequestMapping("/instrumentos")
@RequiredArgsConstructor
public class InstrumentoController {

    private final InstrumentoService instrumentoService;
    private final CadastroInstrumentoService cadastroInstrumentoService;
    private final InativacaoAutomaticaService inativacaoAutomaticaService;

    // ------------------------- vitrine -------------------------

    // O token é opcional aqui: sem ele (visitante) o `usuario` chega nulo. Com
    // ele, o `disponivel` de cada instrumento deixa de descontar o carrinho
    // do próprio cliente.
    @GetMapping
    public ResponseEntity<PaginaResponse<InstrumentoResponse>> listar(
            @PageableDefault(size = 20, sort = "nome", direction = Sort.Direction.ASC) Pageable paginacao,
            @AuthenticationPrincipal UsuarioAutenticado usuario) {

        return ResponseEntity.ok(instrumentoService.listar(paginacao, emailDe(usuario)));
    }

    @GetMapping("/{id}")
    public ResponseEntity<InstrumentoResponse> buscarPorId(
            @PathVariable Long id,
            @AuthenticationPrincipal UsuarioAutenticado usuario) {

        return ResponseEntity.ok(instrumentoService.buscarPorId(id, emailDe(usuario)));
    }

    private String emailDe(UsuarioAutenticado usuario) {
        return usuario == null ? null : usuario.getUsername();
    }

    // ---------------------- administração ----------------------

    // RF0011 — 201 com Location da visão administrativa do instrumento.
    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<InstrumentoAdminResponse> cadastrar(@Valid @RequestBody InstrumentoRequest requisicao) {
        InstrumentoAdminResponse instrumento = cadastroInstrumentoService.cadastrar(requisicao);
        URI local = ServletUriComponentsBuilder.fromCurrentRequest()
                .path("/administracao/{id}").buildAndExpand(instrumento.id()).toUri();
        return ResponseEntity.created(local).body(instrumento);
    }

    // RF0014, com a RN0014 no valor de venda.
    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<InstrumentoAdminResponse> alterar(
            @PathVariable Long id,
            @Valid @RequestBody AlterarInstrumentoRequest requisicao,
            @AuthenticationPrincipal UsuarioAutenticado usuario) {

        return ResponseEntity.ok(cadastroInstrumentoService.alterar(id, requisicao, usuario));
    }

    // RF0015 — qualquer combinação de filtros, ativos e inativos.
    @GetMapping("/administracao")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<PaginaResponse<InstrumentoAdminResponse>> consultar(
            FiltroInstrumentoRequest filtro,
            @PageableDefault(size = 20, sort = "codigo", direction = Sort.Direction.ASC) Pageable paginacao) {

        return ResponseEntity.ok(cadastroInstrumentoService.consultar(filtro, paginacao));
    }

    @GetMapping("/administracao/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<InstrumentoAdminResponse> buscarParaAdministracao(@PathVariable Long id) {
        return ResponseEntity.ok(cadastroInstrumentoService.buscar(id));
    }

    // RF0012 e RN0015 — inativação manual com categoria e justificativa.
    @PatchMapping("/{id}/inativar")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<InstrumentoAdminResponse> inativar(
            @PathVariable Long id,
            @Valid @RequestBody MudarStatusInstrumentoRequest requisicao,
            @AuthenticationPrincipal UsuarioAutenticado usuario) {

        return ResponseEntity.ok(cadastroInstrumentoService.inativar(id, requisicao, usuario));
    }

    // RF0016 e RN0017 — ativação com categoria e justificativa.
    @PatchMapping("/{id}/ativar")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<InstrumentoAdminResponse> ativar(
            @PathVariable Long id,
            @Valid @RequestBody MudarStatusInstrumentoRequest requisicao,
            @AuthenticationPrincipal UsuarioAutenticado usuario) {

        return ResponseEntity.ok(cadastroInstrumentoService.ativar(id, requisicao, usuario));
    }

    @GetMapping("/{id}/historico-status")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<List<HistoricoStatusResponse>> historico(@PathVariable Long id) {
        return ResponseEntity.ok(cadastroInstrumentoService.historico(id));
    }

    // RF0013 e RN0016 — a mesma rotina do agendamento, sob demanda.
    @PostMapping("/inativacao-automatica")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<InativacaoAutomaticaResponse> executarInativacaoAutomatica(
            @AuthenticationPrincipal UsuarioAutenticado usuario) {

        return ResponseEntity.ok(inativacaoAutomaticaService.executar(usuario.getUsername()));
    }

    @GetMapping("/categorias-inativacao")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<List<CategoriaStatusResponse>> categoriasDeInativacao() {
        return ResponseEntity.ok(cadastroInstrumentoService.categoriasDeInativacao());
    }

    @GetMapping("/categorias-ativacao")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<List<CategoriaStatusResponse>> categoriasDeAtivacao() {
        return ResponseEntity.ok(cadastroInstrumentoService.categoriasDeAtivacao());
    }
}
