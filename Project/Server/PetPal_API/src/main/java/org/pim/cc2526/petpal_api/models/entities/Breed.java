package org.pim.cc2526.petpal_api.models.entities;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@Entity
@Table(name = "breeds", schema = "petpal_db")
public class Breed {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_breed", nullable = false)
    private Long id;

    @Column(name = "breed_name", length = Integer.MAX_VALUE)
    private String breedName;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "animal_type")
    private AnimalType animalType;

}