package org.pim.cc2526.petpal_api.utils.mappers;

import org.pim.cc2526.petpal_api.models.dto.pettopia.caretaker_visit.CaretakerVisitResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Caretaker;
import org.pim.cc2526.petpal_api.models.entities.CaretakerVisit;
import org.pim.cc2526.petpal_api.models.entities.Pet;
import org.pim.cc2526.petpal_api.models.entities.User;
import org.springframework.stereotype.Component;

@Component
public class CaretakerVisitMapper {

    public CaretakerVisitResponseDto toResponse(CaretakerVisit v) {
        Caretaker caretaker = v.getCaretaker();
        Pet pet = v.getPet();
        User user = v.getUser();

        return CaretakerVisitResponseDto.builder()
                .id(v.getId())
                .caretakerId(caretaker != null ? caretaker.getId() : null)
                .caretakerFullName(caretaker != null
                        ? caretaker.getFirstName() + " " + caretaker.getLastName() : null)
                .caretakerTitle(caretaker != null ? caretaker.getCaretakerTitle() : null)
                .petId(pet != null ? pet.getId() : null)
                .petName(pet != null ? pet.getName() : null)
                .userId(user != null ? user.getId() : null)
                .startDate(v.getStartDate())
                .endDate(v.getEndDate())
                .status(v.getStatus())
                .build();
    }
}