package org.pim.cc2526.petpal_api.models.entities;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;

@Getter
@Setter
@Entity
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table(name = "vet_clinics", schema = "petpal_db")
public class VetClinic {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_clinic", nullable = false)
    private Long id;

    @Column(name = "clinic_name", length = Integer.MAX_VALUE)
    private String clinicName;

    @Column(name = "address", length = Integer.MAX_VALUE)
    private String address;

    @Column(name = "city", length = Integer.MAX_VALUE)
    private String city;

    @Column(name = "phone_number", length = Integer.MAX_VALUE)
    private String phoneNumber;

    @Column(name = "email", length = Integer.MAX_VALUE)
    private String email;

    @Column(name = "latitude")
    private BigDecimal latitude;

    @Column(name = "longitude")
    private BigDecimal longitude;

    @Column(name = "cover_image", length = Integer.MAX_VALUE)
    private String coverImage;

}