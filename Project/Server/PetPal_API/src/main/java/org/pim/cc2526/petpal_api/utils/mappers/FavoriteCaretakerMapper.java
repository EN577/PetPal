package org.pim.cc2526.petpal_api.utils.mappers;

import org.pim.cc2526.petpal_api.models.dto.pettopia.favorite_caretaker.FavoriteCaretakerResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Caretaker;
import org.pim.cc2526.petpal_api.models.entities.CaretakerType;
import org.pim.cc2526.petpal_api.models.entities.FavoriteCaretaker;
import org.springframework.stereotype.Component;

@Component
public class FavoriteCaretakerMapper {

    public FavoriteCaretakerResponseDto toResponse(FavoriteCaretaker f) {
        Caretaker c = f.getCaretaker();
        CaretakerType t = c != null ? c.getType() : null;

        return FavoriteCaretakerResponseDto.builder()
                .id(f.getId())
                .caretakerId(c != null ? c.getId() : null)
                .caretakerFullName(c != null
                        ? c.getFirstName() + " " + c.getLastName() : null)
                .caretakerTitle(c != null ? c.getCaretakerTitle() : null)
                .typeName(t != null ? t.getType() : null)
                .build();
    }
}
