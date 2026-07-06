package org.pim.cc2526.petpal_api.services.petcare24;

import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.petcare24.doctor.DoctorRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petcare24.doctor.DoctorResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Doctor;
import org.pim.cc2526.petpal_api.models.entities.VetClinic;
import org.pim.cc2526.petpal_api.models.repositories.DoctorRepository;
import org.pim.cc2526.petpal_api.models.repositories.VetClinicRepository;
import org.pim.cc2526.petpal_api.utils.mappers.DoctorMapper;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class DoctorService {

    private final DoctorRepository doctorRepo;
    private final DoctorMapper mapper;
    private final VetClinicRepository clinicRepo;

    //region USER

    public Slice<DoctorResponseDto> list(Long clinicId, Pageable pageable) {
        Slice<Doctor> slice = clinicId != null
                ? doctorRepo.findAllByClinic_Id(clinicId, pageable)
                : doctorRepo.findAllBy(pageable);
        return slice.map(mapper::toResponse);
    }

    public DoctorResponseDto getById(Long id) {
        return mapper.toResponse(doctorRepo.findById(id)
                .orElseThrow(() -> new NotFoundException("Doctor not found: " + id)));
    }

    //endregion

    //region ADMIN

    public DoctorResponseDto create(DoctorRequestDto req) {
        VetClinic clinic = clinicRepo.findById(req.getClinicId())
                .orElseThrow(() -> new NotFoundException(
                        "Clinic not found: " + req.getClinicId()));

        Doctor doctor = new Doctor();
        doctor.setFirstName(req.getFirstName());
        doctor.setLastName(req.getLastName());
        doctor.setClinic(clinic);

        return mapper.toResponse(doctorRepo.save(doctor));
    }

    public DoctorResponseDto update(Long id, DoctorRequestDto req) {
        Doctor doctor = findOrThrow(id);

        VetClinic clinic = clinicRepo.findById(req.getClinicId())
                .orElseThrow(() -> new NotFoundException(
                        "Clinic not found: " + req.getClinicId()));

        doctor.setFirstName(req.getFirstName());
        doctor.setLastName(req.getLastName());
        doctor.setClinic(clinic);

        return mapper.toResponse(doctorRepo.save(doctor));
    }

    public void delete(Long id) {
        if (!doctorRepo.existsById(id))
            throw new NotFoundException("Doctor not found: " + id);
        doctorRepo.deleteById(id);
    }

    //endregion

    public Doctor findOrThrow(Long id) {
        return doctorRepo.findById(id)
                .orElseThrow(() -> new NotFoundException(
                        "Doctor not found: " + id));
    }
}