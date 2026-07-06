package org.pim.cc2526.petpal_api.utils.mappers;

import org.pim.cc2526.petpal_api.models.dto.petmarkt.payment_info.PaymentInfoDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.payment_info.PaymentMethodResponseDto;
import org.pim.cc2526.petpal_api.models.entities.PaymentMethod;
import org.pim.cc2526.petpal_api.models.repositories.PaymentMethodRepository;
import org.springframework.stereotype.Component;

@Component
public class PaymentMethodMapper {
    public PaymentMethodResponseDto toResponse(PaymentMethod pm) {
        return PaymentMethodResponseDto.builder()
                .id(pm.getId())
                .type(pm.getType())
                .details(pm.getDetails())
                .build();
    }
}
