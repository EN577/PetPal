package org.pim.cc2526.petpal_api.models.entities;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@Entity
@Table(name = "caretakers", schema = "petpal_db")
public class Caretaker {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_caretaker", nullable = false)
    private Long id;

    @Column(name = "first_name", length = Integer.MAX_VALUE)
    private String firstName;

    @Column(name = "last_name", length = Integer.MAX_VALUE)
    private String lastName;

    @Column(name = "phone_number", length = Integer.MAX_VALUE)
    private String phoneNumber;

    @Column(name = "email", length = Integer.MAX_VALUE)
    private String email;

    @Column(name = "address", length = Integer.MAX_VALUE)
    private String address;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "type_id")
    private CaretakerType type;

    @Column(name = "description", length = Integer.MAX_VALUE)
    private String description;

    @Column(name = "caretaker_title", length = Integer.MAX_VALUE)
    private String caretakerTitle;

    @Column(name = "image", length = Integer.MAX_VALUE)
    private String image;

}