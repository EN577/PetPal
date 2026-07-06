package org.pim.cc2526.petpal_api.models.entities;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@Entity
@Table(name = "delivery_status", schema = "petpal_db")
public class DeliveryStatus {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_status", nullable = false)
    private Long id;

    @Column(name = "status", length = Integer.MAX_VALUE)
    private String status;

}