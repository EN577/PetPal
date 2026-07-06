package org.pim.cc2526.petpal_api.services.petcare24;

import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.petcare24.vet_clinic.VetClinicRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petcare24.vet_clinic.VetClinicResponseDto;
import org.pim.cc2526.petpal_api.models.entities.VetClinic;
import org.pim.cc2526.petpal_api.models.repositories.VetClinicRepository;
import org.pim.cc2526.petpal_api.utils.mappers.VetClinicMapper;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class VetClinicService {

    private final VetClinicRepository clinicRepo;
    private final VetClinicMapper mapper;

    //region USER

    public Slice<VetClinicResponseDto> search(String keyword, Pageable pageable) {
        return clinicRepo.searchClinics(keyword, pageable).map(mapper::toResponse);
    }

    public VetClinicResponseDto getById(Long id) {
        return mapper.toResponse(findOrThrow(id));
    }

    //endregion

    //region ADMIN

    public List<VetClinicResponseDto> findAll() {
        List<VetClinic> list = (List<VetClinic>) clinicRepo.findAll();

        return list.stream().map(mapper::toResponse).toList();
    }

    public VetClinicResponseDto create(VetClinicRequestDto req) {
        VetClinic clinic = mapper.toEntity(req);

        clinicRepo.save(clinic);
        return mapper.toResponse(clinic);
    }

    public VetClinicResponseDto updateById(Long id, VetClinicRequestDto req) {
        VetClinic clinic = findOrThrow(id);

        mapper.updateEntityFromDto(clinic, req);

        return mapper.toResponse(clinicRepo.save(clinic));
    }

    public void deleteById(Long id) {
        if (!clinicRepo.existsById(id)) {
            throw new NotFoundException("Clinic not found: " + id);
        }

        clinicRepo.deleteById(id);
    }

    //endregion

    public VetClinic findOrThrow(Long id) {
        return clinicRepo.findById(id)
                .orElseThrow(() -> new NotFoundException("Clinic not found: " + id));
    }
}
