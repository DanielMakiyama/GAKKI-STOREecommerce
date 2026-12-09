package com.gakki.store.domain.cliente;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.CreationTimestamp;

import java.time.OffsetDateTime;

/*
 * Instrumento que o cliente curtiu.
 *
 * Guarda só os ids, sem relação com Cliente nem Instrumento: a tela precisa
 * apenas da lista de ids (os dados do instrumento vêm do catálogo, sempre
 * atuais), e as chaves estrangeiras do banco já garantem que os dois existem.
 * Sem relação, listar os favoritos de alguém não carrega entidade nenhuma.
 */
@Entity
@Table(name = "favorito")
@Getter
@Setter
public class Favorito {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "cliente_id", nullable = false)
    private Long clienteId;

    @Column(name = "instrumento_id", nullable = false)
    private Long instrumentoId;

    // @CreationTimestamp pelo mesmo motivo do ItemRetirado: o Hibernate inclui
    // toda coluna mapeada no INSERT e gravaria NULL no lugar do DEFAULT.
    @CreationTimestamp
    @Column(name = "criado_em", nullable = false, updatable = false)
    private OffsetDateTime criadoEm;

    @Override
    public boolean equals(Object outro) {
        if (this == outro) {
            return true;
        }
        if (!(outro instanceof Favorito outroFavorito)) {
            return false;
        }
        return id != null && id.equals(outroFavorito.getId());
    }

    @Override
    public int hashCode() {
        return Favorito.class.hashCode();
    }
}
