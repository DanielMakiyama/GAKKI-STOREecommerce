package com.gakki.store.service;

import com.gakki.store.domain.cliente.Usuario;
import com.gakki.store.domain.cliente.enums.Papel;
import com.gakki.store.domain.vendas.AutorizacaoPreco;
import com.gakki.store.domain.vendas.Categoria;
import com.gakki.store.domain.vendas.Fabricante;
import com.gakki.store.domain.vendas.GrupoPrecificacao;
import com.gakki.store.domain.vendas.HistoricoStatusInstrumento;
import com.gakki.store.domain.vendas.Instrumento;
import com.gakki.store.domain.vendas.enums.TipoMudancaStatus;
import com.gakki.store.dto.request.AlterarInstrumentoRequest;
import com.gakki.store.dto.request.AutorizacaoGerenteRequest;
import com.gakki.store.dto.request.InstrumentoRequest;
import com.gakki.store.dto.request.MudarStatusInstrumentoRequest;
import com.gakki.store.dto.response.InstrumentoAdminResponse;
import com.gakki.store.exception.ConflitoException;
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
import com.gakki.store.security.UsuarioAutenticado;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.Spy;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

// RF0011, RF0012, RF0014, RF0016, RN0011, RN0013, RN0014, RN0015 e RN0017
// — regras do cadastro de instrumentos, isoladas do banco com Mockito.
@ExtendWith(MockitoExtension.class)
@DisplayName("Cadastro de instrumentos (RF0011 a RF0016)")
class CadastroInstrumentoServiceTest {

    private static final String CODIGO_BARRAS = "7890000000003";

    @Mock
    private InstrumentoRepository instrumentoRepository;
    @Mock
    private FabricanteRepository fabricanteRepository;
    @Mock
    private GrupoPrecificacaoRepository grupoPrecificacaoRepository;
    @Mock
    private CategoriaRepository categoriaRepository;
    @Mock
    private ItemEstoqueRepository itemEstoqueRepository;
    @Mock
    private HistoricoStatusInstrumentoRepository historicoRepository;
    @Mock
    private AutorizacaoPrecoRepository autorizacaoPrecoRepository;
    @Mock
    private UsuarioRepository usuarioRepository;
    @Mock
    private PasswordEncoder passwordEncoder;
    @Spy
    private InstrumentoMapper instrumentoMapper = new InstrumentoMapper();
    @InjectMocks
    private CadastroInstrumentoService service;

    private Fabricante boss;
    private GrupoPrecificacao padrao;
    private Categoria pedais;
    private Instrumento pedal;

    private final UsuarioAutenticado administrador =
            autenticado("admin@gakkistore.com", Papel.ADMINISTRADOR);

    @BeforeEach
    void catalogoComUmPedal() {
        boss = new Fabricante();
        boss.setId(3L);
        boss.setNome("Boss");

        padrao = new GrupoPrecificacao();
        padrao.setId(1L);
        padrao.setNome("Padrão 40%");
        padrao.setMargemPercentual(new BigDecimal("40.00"));

        pedais = new Categoria();
        pedais.setId(3L);
        pedais.setNome("Pedais");

        // Custo de lote R$ 500,00 com 40% de margem: piso de R$ 700,00.
        pedal = new Instrumento();
        pedal.setId(3L);
        pedal.setCodigo("INST-0003");
        pedal.setNome("Pedal Boss DS-1 Distortion");
        pedal.setDescricao("Distorção clássica.");
        pedal.setFabricante(boss);
        pedal.setGrupoPrecificacao(padrao);
        pedal.setAnoFabricacao((short) 2021);
        pedal.setCodigoBarras(CODIGO_BARRAS);
        pedal.setPesoKg(new BigDecimal("0.40"));
        pedal.setAlturaCm(new BigDecimal("5.9"));
        pedal.setLarguraCm(new BigDecimal("12.9"));
        pedal.setProfundidadeCm(new BigDecimal("7.3"));
        pedal.setValorVenda(new BigDecimal("700.00"));
        pedal.setQuantidadeEstoque(8);
        pedal.getCategorias().add(pedais);

        lenient().when(fabricanteRepository.findById(3L)).thenReturn(Optional.of(boss));
        lenient().when(grupoPrecificacaoRepository.findById(1L)).thenReturn(Optional.of(padrao));
        lenient().when(categoriaRepository.findAllById(any())).thenReturn(List.of(pedais));
        lenient().when(instrumentoRepository.findCompletoById(3L)).thenReturn(Optional.of(pedal));
        lenient().when(itemEstoqueRepository.maiorCustoDoInstrumento(3L))
                .thenReturn(Optional.of(new BigDecimal("500.00")));
    }

    @Nested
    @DisplayName("RF0011 e RN0011 — cadastro")
    class Cadastro {

        @Test
        @DisplayName("Nasce ativo, com código sequencial, sem estoque e com valor zero até a primeira entrada")
        void cadastraComCodigoEValorZero() {
            when(instrumentoRepository.existsByCodigoBarras("7890000009999")).thenReturn(false);
            when(instrumentoRepository.proximoNumeroDeCodigo()).thenReturn(37L);

            InstrumentoAdminResponse resposta = service.cadastrar(novo("7890000009999"));

            ArgumentCaptor<Instrumento> salvo = ArgumentCaptor.forClass(Instrumento.class);
            verify(instrumentoRepository).save(salvo.capture());
            assertEquals("INST-0037", salvo.getValue().getCodigo());
            assertEquals(0, BigDecimal.ZERO.compareTo(salvo.getValue().getValorVenda()));
            assertEquals(0, salvo.getValue().getQuantidadeEstoque());
            assertTrue(salvo.getValue().isAtivo());
            assertEquals(List.of("Pedais"), resposta.categorias());
            assertEquals("7890000009999", resposta.codigoBarras());
        }

        @Test
        @DisplayName("Código de barras repetido é recusado (409) e nada é gravado")
        void codigoDeBarrasRepetido() {
            when(instrumentoRepository.existsByCodigoBarras(CODIGO_BARRAS)).thenReturn(true);

            assertThrows(ConflitoException.class, () -> service.cadastrar(novo(CODIGO_BARRAS)));
            verify(instrumentoRepository, never()).save(any());
        }

        @Test
        @DisplayName("Ano de fabricação no futuro é recusado")
        void anoNoFuturo() {
            InstrumentoRequest futuro = new InstrumentoRequest("Pedal novo", "Descrição", 3L, 1L, List.of(3L),
                    (short) 2099, "7890000009999", new BigDecimal("0.40"), new BigDecimal("5.9"),
                    new BigDecimal("12.9"), new BigDecimal("7.3"));

            assertThrows(RegraDeNegocioException.class, () -> service.cadastrar(futuro));
            verify(instrumentoRepository, never()).save(any());
        }
    }

    @Nested
    @DisplayName("RF0014 e RN0014 — alteração e preço abaixo da margem")
    class Alteracao {

        @BeforeEach
        void codigoDeBarrasLivre() {
            lenient().when(instrumentoRepository.existsByCodigoBarrasAndIdNot(anyString(), anyLong())).thenReturn(false);
        }

        @Test
        @DisplayName("Preço acima do piso da margem é aceito sem autorização")
        void acimaDoPiso() {
            InstrumentoAdminResponse resposta = service.alterar(3L, alteracao("750.00", null), administrador);

            assertEquals(new BigDecimal("750.00"), resposta.valorVenda());
            assertEquals(new BigDecimal("700.00"), resposta.valorMinimo());
            verify(autorizacaoPrecoRepository, never()).save(any());
        }

        @Test
        @DisplayName("Abaixo do piso sem autorização do gerente é recusado e o preço não muda")
        void abaixoDoPisoSemAutorizacao() {
            RegraDeNegocioException erro = assertThrows(RegraDeNegocioException.class,
                    () -> service.alterar(3L, alteracao("650.00", null), administrador));

            assertTrue(erro.getMessage().contains("gerente de vendas"), erro.getMessage());
            assertTrue(erro.getMessage().contains("R$ 700,00"), erro.getMessage());
            assertEquals(new BigDecimal("700.00"), pedal.getValorVenda());
            verify(autorizacaoPrecoRepository, never()).save(any());
        }

        @Test
        @DisplayName("Abaixo do piso com e-mail e senha do gerente é aceito e a autorização fica registrada")
        void abaixoDoPisoComGerente() {
            Usuario gerente = usuario("gerente@gakkistore.com", Papel.GERENTE_VENDAS, true);
            when(usuarioRepository.findByEmail("gerente@gakkistore.com")).thenReturn(Optional.of(gerente));
            when(passwordEncoder.matches("Gerente@2026", gerente.getSenha())).thenReturn(true);

            InstrumentoAdminResponse resposta = service.alterar(3L,
                    alteracao("650.00", new AutorizacaoGerenteRequest("GERENTE@gakkistore.com", "Gerente@2026")),
                    administrador);

            assertEquals(new BigDecimal("650.00"), resposta.valorVenda());
            ArgumentCaptor<AutorizacaoPreco> registro = ArgumentCaptor.forClass(AutorizacaoPreco.class);
            verify(autorizacaoPrecoRepository).save(registro.capture());
            assertEquals("gerente@gakkistore.com", registro.getValue().getGerenteEmail());
            assertEquals("admin@gakkistore.com", registro.getValue().getSolicitanteEmail());
            assertEquals(new BigDecimal("700.00"), registro.getValue().getValorAnterior());
            assertEquals(new BigDecimal("650.00"), registro.getValue().getValorNovo());
            assertEquals(new BigDecimal("700.00"), registro.getValue().getValorMinimo());
        }

        @Test
        @DisplayName("Senha do gerente errada recusa a autorização")
        void senhaDoGerenteErrada() {
            Usuario gerente = usuario("gerente@gakkistore.com", Papel.GERENTE_VENDAS, true);
            when(usuarioRepository.findByEmail("gerente@gakkistore.com")).thenReturn(Optional.of(gerente));
            when(passwordEncoder.matches("errada", gerente.getSenha())).thenReturn(false);

            RegraDeNegocioException erro = assertThrows(RegraDeNegocioException.class, () -> service.alterar(3L,
                    alteracao("650.00", new AutorizacaoGerenteRequest("gerente@gakkistore.com", "errada")),
                    administrador));

            assertTrue(erro.getMessage().startsWith("Autorização recusada"), erro.getMessage());
            verify(autorizacaoPrecoRepository, never()).save(any());
        }

        @Test
        @DisplayName("Credencial de quem não é gerente de vendas não autoriza")
        void administradorNaoAutoriza() {
            Usuario outroAdmin = usuario("admin@gakkistore.com", Papel.ADMINISTRADOR, true);
            when(usuarioRepository.findByEmail("admin@gakkistore.com")).thenReturn(Optional.of(outroAdmin));

            assertThrows(RegraDeNegocioException.class, () -> service.alterar(3L,
                    alteracao("650.00", new AutorizacaoGerenteRequest("admin@gakkistore.com", "Admin@2026")),
                    administrador));
            verify(autorizacaoPrecoRepository, never()).save(any());
        }

        @Test
        @DisplayName("O gerente logado altera abaixo do piso sem digitar a senha de novo")
        void gerenteLogado() {
            UsuarioAutenticado gerente = autenticado("gerente@gakkistore.com", Papel.GERENTE_VENDAS);

            service.alterar(3L, alteracao("650.00", null), gerente);

            ArgumentCaptor<AutorizacaoPreco> registro = ArgumentCaptor.forClass(AutorizacaoPreco.class);
            verify(autorizacaoPrecoRepository).save(registro.capture());
            assertEquals("gerente@gakkistore.com", registro.getValue().getGerenteEmail());
            verify(usuarioRepository, never()).findByEmail(any());
        }

        @Test
        @DisplayName("Sem custo registrado, o preço só nasce na entrada em estoque (RN0013)")
        void semCustoNaoAceitaPreco() {
            when(itemEstoqueRepository.maiorCustoDoInstrumento(3L)).thenReturn(Optional.empty());
            pedal.setValorVenda(BigDecimal.ZERO.setScale(2));

            assertThrows(RegraDeNegocioException.class,
                    () -> service.alterar(3L, alteracao("100.00", null), administrador));
        }
    }

    @Nested
    @DisplayName("RF0012, RF0016, RN0015 e RN0017 — inativação e ativação")
    class Status {

        @Test
        @DisplayName("Inativar grava categoria e justificativa no histórico")
        void inativa() {
            service.inativar(3L, new MudarStatusInstrumentoRequest("descontinuado",
                    "  Fabricante encerrou a linha.  "), administrador);

            assertFalse(pedal.isAtivo());
            ArgumentCaptor<HistoricoStatusInstrumento> historico =
                    ArgumentCaptor.forClass(HistoricoStatusInstrumento.class);
            verify(historicoRepository).save(historico.capture());
            assertEquals(TipoMudancaStatus.INATIVACAO, historico.getValue().getTipo());
            assertEquals("DESCONTINUADO", historico.getValue().getCategoria());
            assertEquals("Fabricante encerrou a linha.", historico.getValue().getJustificativa());
            assertFalse(historico.getValue().isAutomatica());
            assertEquals("admin@gakkistore.com", historico.getValue().getUsuarioEmail());
        }

        @Test
        @DisplayName("Categoria fora da lista de inativação é recusada")
        void categoriaInvalida() {
            assertThrows(RegraDeNegocioException.class, () -> service.inativar(3L,
                    new MudarStatusInstrumentoRequest("RETORNO_AO_MERCADO", "Categoria de ativação."),
                    administrador));
            assertTrue(pedal.isAtivo());
            verify(historicoRepository, never()).save(any());
        }

        @Test
        @DisplayName("Inativar o que já está inativo responde 409")
        void jaInativo() {
            pedal.setAtivo(false);

            assertThrows(ConflitoException.class, () -> service.inativar(3L,
                    new MudarStatusInstrumentoRequest("OUTRO", "Justificativa qualquer."), administrador));
        }

        @Test
        @DisplayName("Ativar grava a categoria de ativação no histórico")
        void ativa() {
            pedal.setAtivo(false);

            service.ativar(3L, new MudarStatusInstrumentoRequest("REPOSICAO_DE_ESTOQUE",
                    "Fornecedor voltou a entregar."), administrador);

            assertTrue(pedal.isAtivo());
            ArgumentCaptor<HistoricoStatusInstrumento> historico =
                    ArgumentCaptor.forClass(HistoricoStatusInstrumento.class);
            verify(historicoRepository).save(historico.capture());
            assertEquals(TipoMudancaStatus.ATIVACAO, historico.getValue().getTipo());
            assertEquals("REPOSICAO_DE_ESTOQUE", historico.getValue().getCategoria());
        }
    }

    // ------------------------------------------------------------------

    private static InstrumentoRequest novo(String codigoBarras) {
        return new InstrumentoRequest("Pedal Boss SD-1 Super OverDrive", "Overdrive assimétrico.", 3L, 1L,
                List.of(3L), (short) 2022, codigoBarras, new BigDecimal("0.40"), new BigDecimal("5.9"),
                new BigDecimal("12.9"), new BigDecimal("7.3"));
    }

    private AlterarInstrumentoRequest alteracao(String valorVenda, AutorizacaoGerenteRequest autorizacao) {
        return new AlterarInstrumentoRequest(pedal.getNome(), pedal.getDescricao(), 3L, 1L, List.of(3L),
                (short) 2021, CODIGO_BARRAS, new BigDecimal("0.40"), new BigDecimal("5.9"),
                new BigDecimal("12.9"), new BigDecimal("7.3"), new BigDecimal(valorVenda), autorizacao);
    }

    private static Usuario usuario(String email, Papel papel, boolean ativo) {
        Usuario usuario = new Usuario(email, "$2b$10$hash-de-teste", papel);
        usuario.setId(99L);
        usuario.setAtivo(ativo);
        return usuario;
    }

    private static UsuarioAutenticado autenticado(String email, Papel papel) {
        return new UsuarioAutenticado(usuario(email, papel, true));
    }
}
