package org.pim.cc2526.petpal_api.models.dto.pettopia.caretaker;

import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CaretakerResponseDto {
    private Long id;
    private String firstName;
    private String lastName;
    private String phoneNumber;
    private String email;
    private String address;
    private String description;
    private String caretakerTitle;
    private Long typeId;
    private String typeName;
    private String image;
}
