package org.pim.cc2526.petpal_api.models.dto.pettopia.favorite_caretaker;

import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class FavoriteCaretakerRequestDto {
    @NotNull
    private Long caretakerId;
}