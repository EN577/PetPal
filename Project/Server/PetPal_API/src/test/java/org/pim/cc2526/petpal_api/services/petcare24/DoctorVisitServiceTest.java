package org.pim.cc2526.petpal_api.services.petcare24;

import org.junit.jupiter.api.Test;
import org.pim.cc2526.petpal_api.models.dto.StatusChangeRequestDto;
import org.pim.cc2526.petpal_api.models.entities.DoctorVisit;
import org.pim.cc2526.petpal_api.models.entities.User;
import org.pim.cc2526.petpal_api.models.repositories.DoctorRepository;
import org.pim.cc2526.petpal_api.models.repositories.DoctorVisitRepository;
import org.pim.cc2526.petpal_api.models.repositories.PetRepository;
import org.pim.cc2526.petpal_api.models.repositories.UserRepository;
import org.pim.cc2526.petpal_api.utils.Consts;
import org.pim.cc2526.petpal_api.utils.mappers.DoctorVisitMapper;
import org.springframework.test.util.ReflectionTestUtils;

import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class DoctorVisitServiceTest {

    private final DoctorVisitRepository visitRepo = mock(DoctorVisitRepository.class);
    private final DoctorVisitService service = new DoctorVisitService(
            visitRepo,
            mock(DoctorRepository.class),
            mock(PetRepository.class),
            mock(UserRepository.class),
            mock(DoctorVisitMapper.class)
    );

    @Test
    void regularUserCannotMarkVisitCompleted() {
        DoctorVisit visit = visitOwnedBy(1L);
        when(visitRepo.findById(7L)).thenReturn(Optional.of(visit));

        StatusChangeRequestDto request = status(Consts.VISIT_STATUS_COMPLETED);

        assertThatThrownBy(() -> service.updateStatus(7L, request, 1L))
                .isInstanceOf(org.springframework.security.access.AccessDeniedException.class)
                .hasMessageContaining("Only admin");
    }

    private DoctorVisit visitOwnedBy(Long userId) {
        User user = new User();
        user.setId(userId);
        DoctorVisit visit = new DoctorVisit();
        visit.setUser(user);
        visit.setStatus(Consts.VISIT_STATUS_PENDING);
        return visit;
    }

    private StatusChangeRequestDto status(String value) {
        StatusChangeRequestDto request = new StatusChangeRequestDto();
        ReflectionTestUtils.setField(request, "status", value);
        return request;
    }
}
