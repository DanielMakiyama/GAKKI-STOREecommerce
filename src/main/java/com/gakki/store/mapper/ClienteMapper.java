package com.gakki.store.mapper;

import com.gakki.store.domain.cliente.Cliente;
import com.gakki.store.domain.cliente.Usuario;
import com.gakki.store.dto.request.AtualizarClienteRequest;
import com.gakki.store.dto.request.RegistrarClienteRequest;
import com.gakki.store.dto.request.TelefoneRequest;
import com.gakki.store.dto.response.ClienteResponse;
import com.gakki.store.dto.response.ClienteResumoResponse;
import com.gakki.store.dto.response.TelefoneResponse;
import com.gakki.store.repository.ClienteRepository;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;

@Component
public class ClienteMapper {

    // Monta a entidade a partir do cadastro.
    public Cliente paraEntidade(RegistrarClienteRequest requisicao, Usuario usuario, String codigo) {
        Cliente cliente = new Cliente();
        cliente.setUsuario(usuario);
        cliente.setCodigo(codigo);
        cliente.setNome(requisicao.nome().trim());
        cliente.setCpf(Formatos.somenteDigitos(requisicao.cpf()));
        cliente.setGenero(requisicao.genero());
        cliente.setDataNascimento(requisicao.dataNascimento());
        aplicarTelefone(requisicao.telefone(), cliente);
        return cliente;
    }

    // RF0022 - aplica os campos livres da alteração.
    public void aplicar(AtualizarClienteRequest requisicao, Cliente cliente) {
        cliente.setNome(requisicao.nome().trim());
        cliente.setGenero(requisicao.genero());
        cliente.setDataNascimento(requisicao.dataNascimento());
        aplicarTelefone(requisicao.telefone(), cliente);
    }

    // Cadastro visto pelo próprio dono, com o CPF por inteiro.
    public ClienteResponse paraResponseDoDono(Cliente cliente) {
        return montar(cliente, cliente.getCpf());
    }

    //Cadastro visto por terceiros (admin): CPF mascarado
    public ClienteResponse paraResponse(Cliente cliente) {
        return montar(cliente, Formatos.mascararCpf(cliente.getCpf()));
    }

    private ClienteResponse montar(Cliente cliente, String cpf) {
        Usuario usuario = cliente.getUsuario();
        return new ClienteResponse(
                cliente.getId(),
                cliente.getCodigo(),
                cliente.getNome(),
                usuario.getEmail(),
                cpf,
                cliente.getGenero(),
                cliente.getDataNascimento(),
                new TelefoneResponse(
                        cliente.getTelefoneTipo(),
                        cliente.getTelefoneDdd(),
                        cliente.getTelefoneNumero()),
                usuario.getPapel(),
                usuario.isAtivo());
    }

   //Linha da listagem administrativa (RF0024)
    // RN0027 — `ranking` é nulo quando o cliente ainda não comprou nada.
    public ClienteResumoResponse paraResumo(Cliente cliente, ClienteRepository.RankingCliente ranking) {
        Usuario usuario = cliente.getUsuario();
        return new ClienteResumoResponse(
                cliente.getId(),
                cliente.getCodigo(),
                cliente.getNome(),
                usuario.getEmail(),
                Formatos.mascararCpf(cliente.getCpf()),
                usuario.isAtivo(),
                ranking == null ? null : ranking.getPosicao(),
                ranking == null ? BigDecimal.ZERO : ranking.getTotalGasto(),
                ranking == null ? 0L : ranking.getCompras());
    }

    private void aplicarTelefone(TelefoneRequest telefone, Cliente cliente) {
        cliente.setTelefoneTipo(telefone.tipo());
        cliente.setTelefoneDdd(Formatos.somenteDigitos(telefone.ddd()));
        cliente.setTelefoneNumero(Formatos.somenteDigitos(telefone.numero()));
    }
}
