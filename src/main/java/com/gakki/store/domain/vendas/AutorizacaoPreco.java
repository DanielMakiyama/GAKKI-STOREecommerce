package com.gakki.store.domain.vendas;

import com.gakki.store.auditoria.AuditoriaListener;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EntityListeners;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.CreationTimestamp;

import java.math.BigDecimal;
import java.time.OffsetDateTime;

// RN0014 — preço abaixo da margem do grupo, autorizado por um gerente de
// vendas. Fica gravado quem pediu, quem autorizou e de quanto para quanto.

@Entity
@EntityListeners(AuditoriaListener.class)
@Table(name = "autorizacao_preco")
@Getter
@Setter
@NoArgsConstructor
public class AutorizacaoPreco {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "instrumento_id", nullable = false)
    private Instrumento instrumento;

    @Column(name = "valor_anterior", nullable = false, precision = 12, scale = 2)
    private BigDecimal valorAnterior;

    @Column(name = "valor_novo", nullable = false, precision = 12, scale = 2)
    private BigDecimal valorNovo;

    // Custo × (1 + margem do grupo): o piso que só o gerente pode furar.
    @Column(name = "valor_minimo", nullable = false, precision = 12, scale = 2)
    private BigDecimal valorMinimo;

    @Column(name = "gerente_email", nullable = false, length = 150)
    private String gerenteEmail;

    @Column(name = "solicitante_email", length = 150)
    private String solicitanteEmail;

    @CreationTimestamp
    @Column(name = "criado_em", nullable = false, updatable = false)
    private OffsetDateTime criadoEm;

    @Override
    public boolean equals(Object o) {
        if (this == o) {
            return true;
        }
        if (!(o instanceof AutorizacaoPreco outro)) {
            return false;
        }
        return id != null && id.equals(outro.getId());
    }

    @Override
    public int hashCode() {
        return AutorizacaoPreco.class.hashCode();
    }
}
