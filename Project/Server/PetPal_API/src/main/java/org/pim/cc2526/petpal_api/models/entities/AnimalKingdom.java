package org.pim.cc2526.petpal_api.models.entities;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@Entity
@Table(name = "animal_kingdoms", schema = "petpal_db")
public class AnimalKingdom {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_kingdom", nullable = false)
    private Long id;

    @Column(name = "kingdom_name", length = Integer.MAX_VALUE)
    private String kingdomName;

}