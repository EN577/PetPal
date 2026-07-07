package org.pim.cc2526.petpal_api.services.petcare24;

import jakarta.validation.constraints.NotNull;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.StatusChangeRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petcare24.doctor_visit.DoctorVisitResponseDto;
import org.pim.cc2526.petpal_api.models.dto.petcare24.doctor_visit.DoctorVisitRequestDto;
import org.pim.cc2526.petpal_api.models.entities.Doctor;
import org.pim.cc2526.petpal_api.models.entities.DoctorVisit;
import org.pim.cc2526.petpal_api.models.entities.Pet;
import org.pim.cc2526.petpal_api.models.entities.User;
import org.pim.cc2526.petpal_api.models.repositories.DoctorRepository;
import org.pim.cc2526.petpal_api.models.repositories.DoctorVisitRepository;
import org.pim.cc2526.petpal_api.models.repositories.PetRepository;
import org.pim.cc2526.petpal_api.models.repositories.UserRepository;
import org.pim.cc2526.petpal_api.utils.Consts;
import org.pim.cc2526.petpal_api.utils.mappers.DoctorVisitMapper;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;

import java.time.Instant;

@Service
@RequiredArgsConstructor
public class DoctorVisitService {

    private final DoctorVisitRepository visitRepo;
    private final DoctorRepository doctorRepo;
    private final PetRepository petRepo;
    private final UserRepository userRepo;
    private final DoctorVisitMapper mapper;

    public DoctorVisitResponseDto book(Long userId, DoctorVisitRequestDto req) {
        Doctor doctor = doctorRepo.findById(req.getDoctorId())
                .orElseThrow(() -> new NotFoundException("Doctor not found: " + req.getDoctorId()));

        Pet pet = petRepo.findById(req.getPetId())
                .orElseThrow(() -> new NotFoundException("Pet not found: " + req.getPetId()));

        if (!pet.getOwner().getId().equals(userId))
            throw new AccessDeniedException("Pet does not belong to you");

        User user = userRepo.findById(userId)
                .orElseThrow(() -> new NotFoundException("User not found: " + userId));

        DoctorVisit visit = new DoctorVisit();
        visit.setUser(user);
        visit.setDoctor(doctor);
        visit.setPet(pet);
        visit.setVisitDatetime(req.getVisitDateTime());
        visit.setObservation(req.getObservation());
        visit.setStatus(Consts.VISIT_STATUS_PENDING);

        return mapper.toResponse(visitRepo.save(visit));
    }

    public Slice<DoctorVisitResponseDto> listOwn(Long userId, Pageable pageable) {
        return visitRepo.findAllByUser_Id(userId, pageable).map(mapper::toResponse);
    }

    public Slice<DoctorVisitResponseDto> history(Long userId, Pageable pageable) {
        return visitRepo.findHistoryByUserId(userId, Instant.now(), Consts.VISIT_STATUS_COMPLETED, pageable)
                .map(mapper::toResponse);
    }

    public DoctorVisitResponseDto getOwn(Long userId, Long visitId) {
        DoctorVisit visit = findOrThrow(visitId);
        checkOwner(userId, visit);
        return mapper.toResponse(visit);
    }

    public DoctorVisitResponseDto update(Long userId, Long visitId, DoctorVisitRequestDto req) {
        DoctorVisit visit = findOrThrow(visitId);
        checkOwner(userId, visit);

        visit.setVisitDatetime(req.getVisitDateTime());
        visit.setObservation(req.getObservation());
        return mapper.toResponse(visitRepo.save(visit));
    }

    public void cancel(Long userId, Long visitId) {
        DoctorVisit visit = findOrThrow(visitId);
        checkOwner(userId, visit);
        visit.setStatus("CANCELLED");
        visitRepo.save(visit);
    }

    public DoctorVisitResponseDto updateStatus(Long id, @NotNull StatusChangeRequestDto status, Long userId) {
        DoctorVisit visit = findOrThrow(id);
        checkOwner(userId, visit);
        String statusText = validateStatus(status);

        if (statusText.equals(Consts.VISIT_STATUS_COMPLETED)
                || statusText.equals(Consts.VISIT_STATUS_SCHEDULED)) {
            throw new AccessDeniedException("Only admin can set visit status to " + statusText);
        }

        visit.setStatus(statusText);
        return mapper.toResponse(visitRepo.save(visit));
    }

    public DoctorVisitResponseDto updateStatusAsAdmin(Long id, @NotNull StatusChangeRequestDto status) {
        DoctorVisit visit = findOrThrow(id);
        String statusText = validateStatus(status);

        visit.setStatus(statusText);
        return mapper.toResponse(visitRepo.save(visit));
    }

    private String validateStatus(StatusChangeRequestDto status) {
        String statusText = status.getStatus().toUpperCase();

        if (!(statusText.equals(Consts.VISIT_STATUS_PENDING)
        || statusText.equals(Consts.VISIT_STATUS_COMPLETED)
        || statusText.equals(Consts.VISIT_STATUS_CANCELLED)
                || statusText.equals(Consts.VISIT_STATUS_SCHEDULED))) {
            throw new IllegalArgumentException("Invalid status: " + statusText);
        }
        return statusText;
    }

    private DoctorVisit findOrThrow(Long id) {
        return visitRepo.findById(id)
                .orElseThrow(() -> new NotFoundException("Visit not found: " + id));
    }

    private void checkOwner(Long userId, DoctorVisit visit) {
        if (!visit.getUser().getId().equals(userId))
            throw new AccessDeniedException("Visit does not belong to you");
    }


}
