package org.pim.cc2526.petpal_api.models.dto.pettopia.caretaker;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.*;

@Getter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CaretakerRequestDto {
    @NotBlank
    private String firstName;

    @NotBlank
    private String lastName;

    private String phoneNumber;

    @Email
    private String email;

    private String address;

    @NotNull
    private Long typeId;

    private String description;

    @NotBlank
    private String caretakerTitle;

    private String image;
}
