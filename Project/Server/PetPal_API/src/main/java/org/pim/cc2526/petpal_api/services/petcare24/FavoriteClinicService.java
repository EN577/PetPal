package org.pim.cc2526.petpal_api.services.petcare24;

import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.exceptions.AlreadyExistsException;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.petcare24.favorite_clinic.FavoriteClinicRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petcare24.favorite_clinic.FavoriteClinicResponseDto;
import org.pim.cc2526.petpal_api.models.entities.FavoriteClinic;
import org.pim.cc2526.petpal_api.models.entities.User;
import org.pim.cc2526.petpal_api.models.entities.VetClinic;
import org.pim.cc2526.petpal_api.models.repositories.FavoriteClinicRepository;
import org.pim.cc2526.petpal_api.models.repositories.UserRepository;
import org.pim.cc2526.petpal_api.models.repositories.VetClinicRepository;
import org.pim.cc2526.petpal_api.utils.mappers.FavoriteClinicMapper;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class FavoriteClinicService {

    private final FavoriteClinicRepository favoriteRepo;
    private final VetClinicRepository clinicRepo;
    private final UserRepository userRepo;
    private final FavoriteClinicMapper mapper;

    public Slice<FavoriteClinicResponseDto> listOwn(Long userId, Pageable pageable) {
        return favoriteRepo.findAllByUser_Id(userId, pageable).map(mapper::toResponse);
    }

    public FavoriteClinicResponseDto add(Long userId, FavoriteClinicRequestDto req) {
        if (favoriteRepo.existsByUser_IdAndClinic_Id(userId, req.getClinicId()))
            throw new AlreadyExistsException("Clinic already in favorites");

        VetClinic clinic = clinicRepo.findById(req.getClinicId())
                .orElseThrow(() -> new NotFoundException("Clinic not found: " + req.getClinicId()));

        User user = userRepo.findById(userId)
                .orElseThrow(() -> new NotFoundException("User not found: " + userId));

        FavoriteClinic fav = new FavoriteClinic();
        fav.setUser(user);
        fav.setClinic(clinic);

        return mapper.toResponse(favoriteRepo.save(fav));
    }

    public void remove(Long userId, Long favoriteId) {
        FavoriteClinic fav = favoriteRepo.findByIdAndUser_Id(favoriteId, userId)
                .orElseThrow(() -> new NotFoundException("Favorite not found or not yours"));
        favoriteRepo.delete(fav);
    }
}
