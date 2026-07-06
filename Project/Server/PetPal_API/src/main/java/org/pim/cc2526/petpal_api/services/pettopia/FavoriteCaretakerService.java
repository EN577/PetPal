package org.pim.cc2526.petpal_api.services.pettopia;

import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.exceptions.AlreadyExistsException;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.pettopia.favorite_caretaker.FavoriteCaretakerRequestDto;
import org.pim.cc2526.petpal_api.models.dto.pettopia.favorite_caretaker.FavoriteCaretakerResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Caretaker;
import org.pim.cc2526.petpal_api.models.entities.FavoriteCaretaker;
import org.pim.cc2526.petpal_api.models.entities.User;
import org.pim.cc2526.petpal_api.models.repositories.CaretakerRepository;
import org.pim.cc2526.petpal_api.models.repositories.FavoriteCaretakerRepository;
import org.pim.cc2526.petpal_api.models.repositories.UserRepository;
import org.pim.cc2526.petpal_api.utils.mappers.FavoriteCaretakerMapper;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class FavoriteCaretakerService {

    private final FavoriteCaretakerRepository favoriteRepo;
    private final CaretakerRepository caretakerRepo;
    private final FavoriteCaretakerMapper mapper;
    private final UserRepository userRepository;

    public Slice<FavoriteCaretakerResponseDto> listOwn(Long userId, Pageable pageable) {
        return favoriteRepo.findAllByUserId(userId, pageable)
                .map(mapper::toResponse);
    }

    public FavoriteCaretakerResponseDto add(Long userId, FavoriteCaretakerRequestDto req) {
        if (favoriteRepo.existsByUserIdAndCaretakerId(userId, req.getCaretakerId()))
            throw new AlreadyExistsException("Caretaker already in favorites");

        Caretaker caretaker = caretakerRepo.findById(req.getCaretakerId())
                .orElseThrow(() -> new NotFoundException(
                        "Caretaker not found: " + req.getCaretakerId()));

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new NotFoundException(
                        "User not found: " + userId));

        FavoriteCaretaker fav = new FavoriteCaretaker();
        fav.setUser(user);
        fav.setCaretaker(caretaker);

        return mapper.toResponse(favoriteRepo.save(fav));
    }

    public void remove(Long userId, Long favoriteId) {
        FavoriteCaretaker fav = favoriteRepo.findByIdAndUserId(favoriteId, userId)
                .orElseThrow(() -> new NotFoundException(
                        "Favorite not found or not yours"));
        favoriteRepo.delete(fav);
    }
}