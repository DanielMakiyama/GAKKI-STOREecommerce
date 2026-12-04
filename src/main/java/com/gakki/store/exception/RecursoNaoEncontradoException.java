package com.gakki.store.exception;

public class RecursoNaoEncontradoException extends RuntimeException {

    public RecursoNaoEncontradoException(String mensagem) {
        super(mensagem);
    }

    public static RecursoNaoEncontradoException cliente(Long id) {
        return new RecursoNaoEncontradoException("Cliente não encontrado: " + id);
    }

    public static RecursoNaoEncontradoException endereco(Long id) {
        return new RecursoNaoEncontradoException("Endereço não encontrado: " + id);
    }

    public static RecursoNaoEncontradoException cartao(Long id) {
        return new RecursoNaoEncontradoException("Cartão não encontrado: " + id);
    }

    public static RecursoNaoEncontradoException instrumento(Long id) {
        return new RecursoNaoEncontradoException("Instrumento não encontrado: " + id);
    }

    public static RecursoNaoEncontradoException itemDeCarrinho(Long id) {
        return new RecursoNaoEncontradoException("Item do carrinho não encontrado: " + id);
    }

    public static RecursoNaoEncontradoException pedido(Long id) {
        return new RecursoNaoEncontradoException("Pedido não encontrado: " + id);
    }

    public static RecursoNaoEncontradoException cupom(String codigo) {
        return new RecursoNaoEncontradoException("Cupom não encontrado: " + codigo);
    }

    public static RecursoNaoEncontradoException fabricante(Long id) {
        return new RecursoNaoEncontradoException("Fabricante não encontrado: " + id);
    }

    public static RecursoNaoEncontradoException grupoPrecificacao(Long id) {
        return new RecursoNaoEncontradoException("Grupo de precificação não encontrado: " + id);
    }

    public static RecursoNaoEncontradoException categoria(Long id) {
        return new RecursoNaoEncontradoException("Categoria não encontrada: " + id);
    }
}
