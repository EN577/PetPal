package org.pim.cc2526.petpal_api.services.pettopia;

import lombok.RequiredArgsConstructor;
import org.aspectj.weaver.ast.Not;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.pettopia.caretaker.CaretakerRequestDto;
import org.pim.cc2526.petpal_api.models.dto.pettopia.caretaker.CaretakerResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Caretaker;
import org.pim.cc2526.petpal_api.models.entities.CaretakerType;
import org.pim.cc2526.petpal_api.models.repositories.CaretakerRepository;
import org.pim.cc2526.petpal_api.models.repositories.CaretakerTypeRepository;
import org.pim.cc2526.petpal_api.utils.mappers.CaretakerMapper;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class CaretakerService {

    private final CaretakerRepository caretakerRepo;
    private final CaretakerMapper mapper;
    private final CaretakerTypeRepository caretakerTypeRepo;

    //region USER

    public Slice<CaretakerResponseDto> search(String keyword, Long typeId, Pageable pageable) {
        return caretakerRepo
                .searchCaretakers(keyword, typeId, pageable)
                .map(mapper::toResponse);
    }

    public CaretakerResponseDto getById(Long id) {
        return mapper.toResponse(findOrThrow(id));
    }

    //endregion

    //region ADMIN

    public CaretakerResponseDto create(CaretakerRequestDto req) {
        CaretakerType type = caretakerTypeRepo.findById(req.getTypeId())
                .orElseThrow(() -> new NotFoundException(
                        "CaretakerType not found: " + req.getTypeId()));

        Caretaker caretaker = new Caretaker();
        updateFromRequest(req, caretaker, type);

        return mapper.toResponse(caretakerRepo.save(caretaker));
    }

    public CaretakerResponseDto update(Long id, CaretakerRequestDto req) {
        Caretaker caretaker = findOrThrow(id);

        CaretakerType type = caretakerTypeRepo.findById(req.getTypeId())
                .orElseThrow(() -> new NotFoundException(
                        "CaretakerType not found: " + req.getTypeId()));

        updateFromRequest(req, caretaker, type);

        return mapper.toResponse(caretakerRepo.save(caretaker));
    }

    public void delete(Long id) {
        if (!caretakerRepo.existsById(id))
            throw new NotFoundException("Caretaker not found: " + id);
        caretakerRepo.deleteById(id);
    }

    //endregion

    public static void updateFromRequest(CaretakerRequestDto req, Caretaker caretaker, CaretakerType newType) {
        caretaker.setFirstName(req.getFirstName());
        caretaker.setLastName(req.getLastName());
        caretaker.setPhoneNumber(req.getPhoneNumber());
        caretaker.setEmail(req.getEmail());
        caretaker.setAddress(req.getAddress());
        caretaker.setType(newType);
        caretaker.setDescription(req.getDescription());
        caretaker.setCaretakerTitle(req.getCaretakerTitle());
        caretaker.setImage(req.getImage());
    }

    public Caretaker findOrThrow(Long id) {
        return caretakerRepo.findById(id)
                .orElseThrow(() -> new NotFoundException("Caretaker not found: " + id));
    }
}