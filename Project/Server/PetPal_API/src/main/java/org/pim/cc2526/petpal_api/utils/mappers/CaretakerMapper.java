package org.pim.cc2526.petpal_api.utils.mappers;

import org.pim.cc2526.petpal_api.models.dto.pettopia.caretaker.CaretakerRequestDto;
import org.pim.cc2526.petpal_api.models.dto.pettopia.caretaker.CaretakerResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Caretaker;
import org.pim.cc2526.petpal_api.models.entities.CaretakerType;
import org.springframework.stereotype.Component;

@Component
public class CaretakerMapper {

    public CaretakerResponseDto toResponse(Caretaker c) {
        CaretakerType type = c.getType();
        return CaretakerResponseDto.builder()
                .id(c.getId())
                .firstName(c.getFirstName())
                .lastName(c.getLastName())
                .phoneNumber(c.getPhoneNumber())
                .email(c.getEmail())
                .address(c.getAddress())
                .description(c.getDescription())
                .caretakerTitle(c.getCaretakerTitle())
                .typeId(type   != null ? type.getId()   : null)
                .typeName(type != null ? type.getType() : null)
                .image(c.getImage())
                .build();
    }
}