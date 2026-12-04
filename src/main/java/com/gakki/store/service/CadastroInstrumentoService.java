package com.gakki.store.service;

import com.gakki.store.domain.cliente.Usuario;
import com.gakki.store.domain.cliente.enums.Papel;
import com.gakki.store.domain.vendas.AutorizacaoPreco;
import com.gakki.store.domain.vendas.Categoria;
import com.gakki.store.domain.vendas.GrupoPrecificacao;
import com.gakki.store.domain.vendas.HistoricoStatusInstrumento;
import com.gakki.store.domain.vendas.Instrumento;
import com.gakki.store.domain.vendas.enums.CategoriaAtivacao;
import com.gakki.store.domain.vendas.enums.CategoriaInativacao;
import com.gakki.store.domain.vendas.enums.TipoMudancaStatus;
import com.gakki.store.dto.request.AlterarInstrumentoRequest;
import com.gakki.store.dto.request.AutorizacaoGerenteRequest;
import com.gakki.store.dto.request.FiltroInstrumentoRequest;
import com.gakki.store.dto.request.InstrumentoRequest;
import com.gakki.store.dto.request.MudarStatusInstrumentoRequest;
import com.gakki.store.dto.response.CategoriaStatusResponse;
import com.gakki.store.dto.response.FabricanteResponse;
import com.gakki.store.dto.response.GrupoPrecificacaoResponse;
import com.gakki.store.dto.response.HistoricoStatusResponse;
import com.gakki.store.dto.response.InstrumentoAdminResponse;
import com.gakki.store.dto.response.PaginaResponse;
import com.gakki.store.exception.ConflitoException;
import com.gakki.store.exception.RecursoNaoEncontradoException;
import com.gakki.store.exception.RegraDeNegocioException;
import com.gakki.store.mapper.InstrumentoMapper;
import com.gakki.store.repository.AutorizacaoPrecoRepository;
import com.gakki.store.repository.CategoriaRepository;
import com.gakki.store.repository.FabricanteRepository;
import com.gakki.store.repository.GrupoPrecificacaoRepository;
import com.gakki.store.repository.HistoricoStatusInstrumentoRepository;
import com.gakki.store.repository.InstrumentoRepository;
import com.gakki.store.repository.ItemEstoqueRepository;
import com.gakki.store.repository.UsuarioRepository;
import com.gakki.store.repository.spec.InstrumentoSpecification;
import com.gakki.store.security.UsuarioAutenticado;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Year;
import java.util.Arrays;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * Manutenção do catálogo pelo administrador (RF0011 a RF0016).
 *
 * <p>Separado do {@link InstrumentoService}, que atende a vitrine: aqui
 * entram os inativos, os dados de custo e as regras de cadastro (RN0011),
 * de preço (RN0013, RN0014) e de status (RN0015, RN0017).
 */
@Service
@RequiredArgsConstructor
public class CadastroInstrumentoService {

    private static final Locale PT_BR = Locale.of("pt", "BR");

    private final InstrumentoRepository instrumentoRepository;
    private final FabricanteRepository fabricanteRepository;
    private final GrupoPrecificacaoRepository grupoPrecificacaoRepository;
    private final CategoriaRepository categoriaRepository;
    private final ItemEstoqueRepository itemEstoqueRepository;
    private final HistoricoStatusInstrumentoRepository historicoRepository;
    private final AutorizacaoPrecoRepository autorizacaoPrecoRepository;
    private final UsuarioRepository usuarioRepository;
    private final PasswordEncoder passwordEncoder;
    private final InstrumentoMapper instrumentoMapper;

    // ---------------------------------------------------------------
    // RF0011 — cadastro
    // ---------------------------------------------------------------

    /**
     * Cadastra o instrumento ativo, sem estoque e com valor de venda zero.
     *
     * <p>O preço não vem do formulário: pela RN0013 ele é a margem do
     * grupo sobre o custo, e o custo só existe na primeira entrada em
     * estoque (RF0051), que é quando a RF0052 o calcula. Até lá o
     * instrumento aparece para o administrador, mas não na vitrine.
     */
    @Transactional
    public InstrumentoAdminResponse cadastrar(InstrumentoRequest requisicao) {
        Dados dados = Dados.de(requisicao);
        validarAno(dados.anoFabricacao());

        if (instrumentoRepository.existsByCodigoBarras(dados.codigoBarras())) {
            throw codigoDeBarrasRepetido(dados.codigoBarras());
        }

        Instrumento instrumento = new Instrumento();
        instrumento.setCodigo("INST-%04d".formatted(instrumentoRepository.proximoNumeroDeCodigo()));
        aplicar(dados, instrumento);
        instrumento.setValorVenda(BigDecimal.ZERO.setScale(2));
        instrumento.setQuantidadeEstoque(0);
        instrumento.setAtivo(true);

        instrumentoRepository.save(instrumento);
        return responder(instrumento);
    }

    // ---------------------------------------------------------------
    // RF0014 — alteração, com a RN0014 no preço
    // ---------------------------------------------------------------

    @Transactional
    public InstrumentoAdminResponse alterar(Long id, AlterarInstrumentoRequest requisicao,
                                            UsuarioAutenticado solicitante) {
        Instrumento instrumento = instrumentoCompleto(id);
        Dados dados = Dados.de(requisicao);
        validarAno(dados.anoFabricacao());

        if (instrumentoRepository.existsByCodigoBarrasAndIdNot(dados.codigoBarras(), id)) {
            throw codigoDeBarrasRepetido(dados.codigoBarras());
        }

        BigDecimal valorAnterior = instrumento.getValorVenda();
        Long grupoAnteriorId = instrumento.getGrupoPrecificacao().getId();

        aplicar(dados, instrumento);

        BigDecimal valorNovo = requisicao.valorVenda().setScale(2, RoundingMode.HALF_UP);
        boolean precoMudou = valorNovo.compareTo(valorAnterior) != 0;
        boolean grupoMudou = !grupoAnteriorId.equals(instrumento.getGrupoPrecificacao().getId());

        if (precoMudou || grupoMudou) {
            validarPreco(instrumento, valorAnterior, valorNovo, requisicao.autorizacaoGerente(), solicitante);
        }
        instrumento.setValorVenda(valorNovo);

        return responder(instrumento);
    }

    /**
     * RN0013 e RN0014 — o preço tem um piso: o maior custo do instrumento
     * acrescido da margem do grupo. Acima dele o administrador altera
     * livremente; abaixo, só com a autorização de um gerente de vendas,
     * que fica registrada.
     */
    private void validarPreco(Instrumento instrumento, BigDecimal valorAnterior, BigDecimal valorNovo,
                              AutorizacaoGerenteRequest autorizacao, UsuarioAutenticado solicitante) {
        Optional<BigDecimal> maiorCusto = itemEstoqueRepository.maiorCustoDoInstrumento(instrumento.getId());

        if (maiorCusto.isEmpty()) {
            if (valorNovo.signum() != 0) {
                throw new RegraDeNegocioException(
                        "O instrumento ainda não tem custo registrado. O valor de venda é calculado pela "
                                + "margem do grupo na primeira entrada em estoque (RN0013).");
            }
            return;
        }

        GrupoPrecificacao grupo = instrumento.getGrupoPrecificacao();
        BigDecimal valorMinimo = EstoqueService.valorDeVenda(maiorCusto.get(), grupo.getMargemPercentual());

        if (valorNovo.compareTo(valorMinimo) >= 0) {
            return;
        }

        String gerenteEmail = gerenteQueAutoriza(autorizacao, solicitante, valorNovo, valorMinimo, grupo);

        AutorizacaoPreco registro = new AutorizacaoPreco();
        registro.setInstrumento(instrumento);
        registro.setValorAnterior(valorAnterior);
        registro.setValorNovo(valorNovo);
        registro.setValorMinimo(valorMinimo);
        registro.setGerenteEmail(gerenteEmail);
        registro.setSolicitanteEmail(solicitante == null ? null : solicitante.getUsername());
        autorizacaoPrecoRepository.save(registro);
    }

    // O próprio gerente logado não precisa digitar a senha de novo. Para o
    // administrador, a senha do gerente é conferida na hora; nenhuma
    // sessão é aberta para ele.
    private String gerenteQueAutoriza(AutorizacaoGerenteRequest autorizacao, UsuarioAutenticado solicitante,
                                      BigDecimal valorNovo, BigDecimal valorMinimo, GrupoPrecificacao grupo) {
        if (solicitante != null && solicitante.getPapel() == Papel.GERENTE_VENDAS) {
            return solicitante.getUsername();
        }

        if (autorizacao == null) {
            throw new RegraDeNegocioException(
                    ("O valor de %s está abaixo do mínimo de %s, calculado pela margem de %s%% do grupo %s. "
                            + "É necessária a autorização de um gerente de vendas (RN0014).")
                            .formatted(moeda(valorNovo), moeda(valorMinimo),
                                    grupo.getMargemPercentual().stripTrailingZeros().toPlainString(),
                                    grupo.getNome()));
        }

        String email = autorizacao.email().trim().toLowerCase(Locale.ROOT);
        Usuario gerente = usuarioRepository.findByEmail(email)
                .filter(usuario -> usuario.getPapel() == Papel.GERENTE_VENDAS)
                .filter(Usuario::isAtivo)
                .filter(usuario -> passwordEncoder.matches(autorizacao.senha(), usuario.getSenha()))
                // 400, e não 401: quem está logado continua sendo o
                // administrador, e um 401 derrubaria a sessão dele no front.
                .orElseThrow(() -> new RegraDeNegocioException(
                        "Autorização recusada: e-mail ou senha do gerente de vendas inválidos."));

        return gerente.getEmail();
    }

    // ---------------------------------------------------------------
    // RF0012 e RF0016 — inativação e ativação manuais (RN0015, RN0017)
    // ---------------------------------------------------------------

    @Transactional
    public InstrumentoAdminResponse inativar(Long id, MudarStatusInstrumentoRequest requisicao,
                                             UsuarioAutenticado solicitante) {
        Instrumento instrumento = instrumentoCompleto(id);
        if (!instrumento.isAtivo()) {
            throw new ConflitoException("O instrumento %s já está inativo.".formatted(instrumento.getCodigo()));
        }

        CategoriaInativacao categoria = categoriaDeInativacao(requisicao.categoria());
        instrumento.setAtivo(false);
        registrarHistorico(instrumento, TipoMudancaStatus.INATIVACAO, categoria.name(),
                requisicao.justificativa(), false, emailDe(solicitante));

        return responder(instrumento);
    }

    @Transactional
    public InstrumentoAdminResponse ativar(Long id, MudarStatusInstrumentoRequest requisicao,
                                           UsuarioAutenticado solicitante) {
        Instrumento instrumento = instrumentoCompleto(id);
        if (instrumento.isAtivo()) {
            throw new ConflitoException("O instrumento %s já está ativo.".formatted(instrumento.getCodigo()));
        }

        CategoriaAtivacao categoria = categoriaDeAtivacao(requisicao.categoria());
        instrumento.setAtivo(true);
        registrarHistorico(instrumento, TipoMudancaStatus.ATIVACAO, categoria.name(),
                requisicao.justificativa(), false, emailDe(solicitante));

        return responder(instrumento);
    }

    // Também usado pela inativação automática (RF0013, RN0016).
    void registrarHistorico(Instrumento instrumento, TipoMudancaStatus tipo, String categoria,
                            String justificativa, boolean automatica, String usuarioEmail) {
        HistoricoStatusInstrumento historico = new HistoricoStatusInstrumento();
        historico.setInstrumento(instrumento);
        historico.setTipo(tipo);
        historico.setCategoria(categoria);
        historico.setJustificativa(justificativa.trim());
        historico.setAutomatica(automatica);
        historico.setUsuarioEmail(usuarioEmail);
        historicoRepository.save(historico);
    }

    @Transactional(readOnly = true)
    public List<HistoricoStatusResponse> historico(Long id) {
        if (!instrumentoRepository.existsById(id)) {
            throw RecursoNaoEncontradoException.instrumento(id);
        }
        return historicoRepository.findByInstrumentoIdOrderByCriadoEmDescIdDesc(id).stream()
                .map(instrumentoMapper::paraHistorico)
                .toList();
    }

    // ---------------------------------------------------------------
    // RF0015 — consulta administrativa
    // ---------------------------------------------------------------

    @Transactional(readOnly = true)
    public PaginaResponse<InstrumentoAdminResponse> consultar(FiltroInstrumentoRequest filtro, Pageable paginacao) {
        Page<Instrumento> pagina = instrumentoRepository.findAll(InstrumentoSpecification.comFiltros(filtro), paginacao);

        List<Long> ids = pagina.getContent().stream().map(Instrumento::getId).toList();
        Map<Long, BigDecimal> custos = ids.isEmpty()
                ? Map.of()
                : itemEstoqueRepository.maioresCustos(ids).stream()
                        .collect(Collectors.toMap(ItemEstoqueRepository.MaiorCusto::getInstrumentoId,
                                ItemEstoqueRepository.MaiorCusto::getMaiorCusto));

        return PaginaResponse.de(pagina.map(instrumento ->
                responder(instrumento, Optional.ofNullable(custos.get(instrumento.getId())))));
    }

    @Transactional(readOnly = true)
    public InstrumentoAdminResponse buscar(Long id) {
        return responder(instrumentoCompleto(id));
    }

    // ---------------------------------------------------------------
    // Listas de seleção do formulário
    // ---------------------------------------------------------------

    @Transactional(readOnly = true)
    public List<FabricanteResponse> fabricantes() {
        return fabricanteRepository.findAllByOrderByNomeAsc().stream()
                .map(instrumentoMapper::paraFabricanteResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<GrupoPrecificacaoResponse> gruposDePrecificacao() {
        return grupoPrecificacaoRepository.findByAtivoTrueOrderByNomeAsc().stream()
                .map(instrumentoMapper::paraGrupoResponse)
                .toList();
    }

    public List<CategoriaStatusResponse> categoriasDeInativacao() {
        return Arrays.stream(CategoriaInativacao.values())
                .map(categoria -> new CategoriaStatusResponse(categoria.name(), categoria.getRotulo()))
                .toList();
    }

    public List<CategoriaStatusResponse> categoriasDeAtivacao() {
        return Arrays.stream(CategoriaAtivacao.values())
                .map(categoria -> new CategoriaStatusResponse(categoria.name(), categoria.getRotulo()))
                .toList();
    }

    // ---------------------------------------------------------------
    // Apoio
    // ---------------------------------------------------------------

    private void aplicar(Dados dados, Instrumento instrumento) {
        instrumento.setNome(dados.nome());
        instrumento.setDescricao(dados.descricao());
        instrumento.setFabricante(fabricanteRepository.findById(dados.fabricanteId())
                .orElseThrow(() -> RecursoNaoEncontradoException.fabricante(dados.fabricanteId())));
        instrumento.setGrupoPrecificacao(grupoAtivo(dados.grupoPrecificacaoId()));
        instrumento.setAnoFabricacao(dados.anoFabricacao());
        instrumento.setCodigoBarras(dados.codigoBarras());
        instrumento.setPesoKg(dados.pesoKg());
        instrumento.setAlturaCm(dados.alturaCm());
        instrumento.setLarguraCm(dados.larguraCm());
        instrumento.setProfundidadeCm(dados.profundidadeCm());

        // RN0012 — substitui o conjunto inteiro: o formulário manda todas
        // as categorias marcadas, não só as novas.
        instrumento.getCategorias().clear();
        instrumento.getCategorias().addAll(categorias(dados.categoriaIds()));
    }

    private GrupoPrecificacao grupoAtivo(Long id) {
        GrupoPrecificacao grupo = grupoPrecificacaoRepository.findById(id)
                .orElseThrow(() -> RecursoNaoEncontradoException.grupoPrecificacao(id));
        if (!grupo.isAtivo()) {
            throw new RegraDeNegocioException("O grupo de precificação %s está inativo.".formatted(grupo.getNome()));
        }
        return grupo;
    }

    private List<Categoria> categorias(Set<Long> ids) {
        List<Categoria> encontradas = categoriaRepository.findAllById(ids);
        if (encontradas.size() != ids.size()) {
            Set<Long> achadas = encontradas.stream().map(Categoria::getId).collect(Collectors.toSet());
            Long faltando = ids.stream().filter(id -> !achadas.contains(id)).findFirst().orElse(null);
            throw RecursoNaoEncontradoException.categoria(faltando);
        }
        return encontradas;
    }

    private void validarAno(Short ano) {
        int limite = Year.now().getValue() + 1;
        if (ano > limite) {
            throw new RegraDeNegocioException(
                    "O ano de fabricação não pode ser posterior a %d.".formatted(limite));
        }
    }

    private CategoriaInativacao categoriaDeInativacao(String valor) {
        try {
            return CategoriaInativacao.valueOf(valor.trim().toUpperCase(Locale.ROOT));
        } catch (IllegalArgumentException e) {
            throw new RegraDeNegocioException("Categoria de inativação inválida: " + valor + ".");
        }
    }

    private CategoriaAtivacao categoriaDeAtivacao(String valor) {
        try {
            return CategoriaAtivacao.valueOf(valor.trim().toUpperCase(Locale.ROOT));
        } catch (IllegalArgumentException e) {
            throw new RegraDeNegocioException("Categoria de ativação inválida: " + valor + ".");
        }
    }

    private Instrumento instrumentoCompleto(Long id) {
        return instrumentoRepository.findCompletoById(id)
                .orElseThrow(() -> RecursoNaoEncontradoException.instrumento(id));
    }

    private InstrumentoAdminResponse responder(Instrumento instrumento) {
        return responder(instrumento, itemEstoqueRepository.maiorCustoDoInstrumento(instrumento.getId()));
    }

    private InstrumentoAdminResponse responder(Instrumento instrumento, Optional<BigDecimal> maiorCusto) {
        BigDecimal valorMinimo = maiorCusto
                .map(custo -> EstoqueService.valorDeVenda(custo, instrumento.getGrupoPrecificacao().getMargemPercentual()))
                .orElse(null);
        return instrumentoMapper.paraAdminResponse(instrumento, maiorCusto.orElse(null), valorMinimo);
    }

    private static ConflitoException codigoDeBarrasRepetido(String codigoBarras) {
        return new ConflitoException("Já existe um instrumento com o código de barras %s.".formatted(codigoBarras));
    }

    private static String emailDe(UsuarioAutenticado usuario) {
        return usuario == null ? null : usuario.getUsername();
    }

    // "R$ 1.234,56" com espaço comum: o NumberFormat de moeda usa espaço
    // não separável, que atrapalha quem compara o texto da mensagem.
    private static String moeda(BigDecimal valor) {
        return String.format(PT_BR, "R$ %,.2f", valor);
    }

    // Os campos comuns ao cadastro e à alteração, já normalizados.
    private record Dados(String nome, String descricao, Long fabricanteId, Long grupoPrecificacaoId,
                         Set<Long> categoriaIds, Short anoFabricacao, String codigoBarras,
                         BigDecimal pesoKg, BigDecimal alturaCm, BigDecimal larguraCm,
                         BigDecimal profundidadeCm) {

        static Dados de(InstrumentoRequest r) {
            return new Dados(r.nome().trim(), r.descricao().trim(), r.fabricanteId(), r.grupoPrecificacaoId(),
                    new LinkedHashSet<>(r.categoriaIds()), r.anoFabricacao(), r.codigoBarras().trim(),
                    r.pesoKg(), r.alturaCm(), r.larguraCm(), r.profundidadeCm());
        }

        static Dados de(AlterarInstrumentoRequest r) {
            return new Dados(r.nome().trim(), r.descricao().trim(), r.fabricanteId(), r.grupoPrecificacaoId(),
                    new LinkedHashSet<>(r.categoriaIds()), r.anoFabricacao(), r.codigoBarras().trim(),
                    r.pesoKg(), r.alturaCm(), r.larguraCm(), r.profundidadeCm());
        }
    }
}
