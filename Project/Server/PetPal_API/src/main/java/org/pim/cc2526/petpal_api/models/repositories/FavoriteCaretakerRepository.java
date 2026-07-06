package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.FavoriteCaretaker;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.repository.CrudRepository;

import java.util.Optional;

public interface FavoriteCaretakerRepository extends CrudRepository<FavoriteCaretaker, Long> {
    Slice<FavoriteCaretaker> findAllByUserId(Long userId, Pageable pageable);
    boolean existsByUserIdAndCaretakerId(Long userId, Long caretakerId);
    Optional<FavoriteCaretaker> findByIdAndUserId(Long id, Long userId);
}