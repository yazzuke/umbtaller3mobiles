package co.cash.api.model;

import jakarta.persistence.*;
import lombok.Data;

@Data
@Entity
@Table(name = "agenda")
public class Agenda {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_agenda")
    private Integer idAgenda;

    @Column(nullable = false, length = 50)
    private String fecha;

    @Column(nullable = false, length = 255)
    private String asunto;

    @Column(nullable = false, length = 255)
    private String actividad;
}
