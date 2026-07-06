package org.pim.cc2526.petpal_api.models.dto.pettopia.favorite_caretaker;

import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class FavoriteCaretakerResponseDto {
    private Long id;
    private Long caretakerId;
    private String caretakerFullName;
    private String caretakerTitle;
    private String typeName;
}
