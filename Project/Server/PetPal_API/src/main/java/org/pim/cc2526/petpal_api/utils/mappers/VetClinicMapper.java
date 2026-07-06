package org.pim.cc2526.petpal_api.utils.mappers;

import org.pim.cc2526.petpal_api.models.dto.petcare24.vet_clinic.VetClinicRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petcare24.vet_clinic.VetClinicResponseDto;
import org.pim.cc2526.petpal_api.models.entities.VetClinic;
import org.springframework.stereotype.Component;

@Component
public class VetClinicMapper {

    public VetClinicResponseDto toResponse(VetClinic c) {
        return VetClinicResponseDto.builder()
                .id(c.getId())
                .clinicName(c.getClinicName())
                .address(c.getAddress())
                .city(c.getCity())
                .phoneNumber(c.getPhoneNumber())
                .email(c.getEmail())
                .latitude(c.getLatitude())
                .longitude(c.getLongitude())
                .coverImage(c.getCoverImage())
                .build();
    }

    public VetClinic toEntity(VetClinicRequestDto req) {
        return VetClinic.builder()
                .clinicName(req.getClinicName())
                .address(req.getAddress())
                .city(req.getCity())
                .phoneNumber(req.getPhoneNumber())
                .email(req.getEmail())
                .latitude(req.getLatitude())
                .longitude(req.getLongitude())
                .coverImage(req.getCoverImage())
                .build();
    } 

    public void updateEntityFromDto(VetClinic c, VetClinicRequestDto dto) {
        c.setClinicName(dto.getClinicName());
        c.setAddress(dto.getAddress());
        c.setCity(dto.getCity());
        c.setPhoneNumber(dto.getPhoneNumber());
        c.setEmail(dto.getEmail());
        c.setLatitude(dto.getLatitude());
        c.setLongitude(dto.getLongitude());
        c.setCoverImage(dto.getCoverImage());
    }
}
