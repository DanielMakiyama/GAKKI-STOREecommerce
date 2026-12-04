package com.gakki.store.domain.vendas;

import com.gakki.store.auditoria.AuditoriaListener;
import com.gakki.store.domain.vendas.enums.TipoMudancaStatus;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EntityListeners;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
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

import java.time.OffsetDateTime;

// RN0015, RN0016 e RN0017 — cada ativação ou inativação de instrumento,
// com a categoria e a justificativa. Só é inserido, nunca alterado.
//
// A categoria é texto, e não um enum só: a de inativação e a de ativação
// têm listas diferentes (CategoriaInativacao, CategoriaAtivacao). Quem
// garante que a categoria combina com o tipo é o service e, por baixo
// dele, o CHECK da tabela.

@Entity
@EntityListeners(AuditoriaListener.class)
@Table(name = "historico_status_instrumento")
@Getter
@Setter
@NoArgsConstructor
public class HistoricoStatusInstrumento {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "instrumento_id", nullable = false)
    private Instrumento instrumento;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 10)
    private TipoMudancaStatus tipo;

    @Column(nullable = false, length = 30)
    private String categoria;

    @Column(nullable = false, length = 255)
    private String justificativa;

    // RF0013 — TRUE quando foi a rotina de inativação automática.
    @Column(nullable = false)
    private boolean automatica;

    // NULL quando foi a rotina agendada, que não tem usuário.
    @Column(name = "usuario_email", length = 150)
    private String usuarioEmail;

    @CreationTimestamp
    @Column(name = "criado_em", nullable = false, updatable = false)
    private OffsetDateTime criadoEm;

    @Override
    public boolean equals(Object o) {
        if (this == o) {
            return true;
        }
        if (!(o instanceof HistoricoStatusInstrumento outro)) {
            return false;
        }
        return id != null && id.equals(outro.getId());
    }

    @Override
    public int hashCode() {
        return HistoricoStatusInstrumento.class.hashCode();
    }
}
