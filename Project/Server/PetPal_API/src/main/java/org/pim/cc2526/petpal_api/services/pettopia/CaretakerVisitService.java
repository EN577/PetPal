package org.pim.cc2526.petpal_api.services.pettopia;

import jakarta.validation.constraints.NotNull;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.StatusChangeRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petcare24.doctor_visit.DoctorVisitResponseDto;
import org.pim.cc2526.petpal_api.models.dto.pettopia.caretaker_visit.CaretakerVisitRequestDto;
import org.pim.cc2526.petpal_api.models.dto.pettopia.caretaker_visit.CaretakerVisitResponseDto;
import org.pim.cc2526.petpal_api.models.entities.*;
import org.pim.cc2526.petpal_api.models.repositories.CaretakerRepository;
import org.pim.cc2526.petpal_api.models.repositories.CaretakerVisitRepository;
import org.pim.cc2526.petpal_api.models.repositories.PetRepository;
import org.pim.cc2526.petpal_api.models.repositories.UserRepository;
import org.pim.cc2526.petpal_api.utils.Consts;
import org.pim.cc2526.petpal_api.utils.mappers.CaretakerVisitMapper;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class CaretakerVisitService {

    private final CaretakerVisitRepository visitRepo;
    private final CaretakerRepository caretakerRepo;
    private final PetRepository petRepo;
    private final CaretakerVisitMapper mapper;
    private final UserRepository userRepository;

    public CaretakerVisitResponseDto book(Long userId, CaretakerVisitRequestDto req) {
        Caretaker caretaker = caretakerRepo.findById(req.getCaretakerId())
                .orElseThrow(() -> new NotFoundException(
                        "Caretaker not found: " + req.getCaretakerId()));

        Pet pet = petRepo.findById(req.getPetId())
                .orElseThrow(() -> new NotFoundException(
                        "Pet not found: " + req.getPetId()));

        if (!pet.getOwner().getId().equals(userId))
            throw new AccessDeniedException("Pet does not belong to you");

        if (!req.getEndDate().isAfter(req.getStartDate()))
            throw new IllegalArgumentException("End date must be after start date");

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new NotFoundException(
                        "User not found: " + userId));

        CaretakerVisit visit = new CaretakerVisit();
        visit.setUser(user);
        visit.setCaretaker(caretaker);
        visit.setPet(pet);
        visit.setStartDate(req.getStartDate());
        visit.setEndDate(req.getEndDate());
        visit.setStatus(Consts.VISIT_STATUS_PENDING);

        return mapper.toResponse(visitRepo.save(visit));
    }

    public Slice<CaretakerVisitResponseDto> listOwn(Long userId, Pageable pageable) {
        return visitRepo.findAllByUserId(userId, pageable)
                .map(mapper::toResponse);
    }

    public Slice<CaretakerVisitResponseDto> history(Long userId, Pageable pageable) {
        return visitRepo.findHistoryByUserId(
                        userId, Consts.VISIT_STATUS_COMPLETED, pageable)
                .map(mapper::toResponse);
    }

    public CaretakerVisitResponseDto getOwn(Long userId, Long visitId) {
        CaretakerVisit visit = findOrThrow(visitId);
        checkOwner(userId, visit);
        return mapper.toResponse(visit);
    }

    public CaretakerVisitResponseDto update(Long userId, Long visitId, CaretakerVisitRequestDto req) {
        CaretakerVisit visit = findOrThrow(visitId);
        checkOwner(userId, visit);

        if (!req.getEndDate().isAfter(req.getStartDate()))
            throw new IllegalArgumentException("End date must be after start date");

        visit.setStartDate(req.getStartDate());
        visit.setEndDate(req.getEndDate());
        return mapper.toResponse(visitRepo.save(visit));
    }

    public void cancel(Long userId, Long visitId) {
        CaretakerVisit visit = findOrThrow(visitId);
        checkOwner(userId, visit);
        visit.setStatus(Consts.VISIT_STATUS_CANCELLED);
        visitRepo.save(visit);
    }

    public CaretakerVisitResponseDto updateStatus(Long id, @NotNull StatusChangeRequestDto status, Long userId) {
        CaretakerVisit visit = findOrThrow(id);
        checkOwner(userId, visit);
        String statusText = validateStatus(status);

        if (statusText.equals(Consts.VISIT_STATUS_COMPLETED)
                || statusText.equals(Consts.VISIT_STATUS_SCHEDULED)) {
            throw new AccessDeniedException("Only admin can set visit status to " + statusText);
        }

        visit.setStatus(statusText);
        return mapper.toResponse(visitRepo.save(visit));
    }

    public CaretakerVisitResponseDto updateStatusAsAdmin(Long id, @NotNull StatusChangeRequestDto status) {
        CaretakerVisit visit = findOrThrow(id);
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

    private CaretakerVisit findOrThrow(Long id) {
        return visitRepo.findById(id)
                .orElseThrow(() -> new NotFoundException("Visit not found: " + id));
    }

    private void checkOwner(Long userId, CaretakerVisit visit) {
        if (!visit.getUser().getId().equals(userId))
            throw new AccessDeniedException("Visit does not belong to you");
    }
}
