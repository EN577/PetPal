package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.Doctor;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.repository.CrudRepository;

public interface DoctorRepository extends CrudRepository<Doctor, Long> {
    Slice<Doctor> findAllByClinic_Id(Long clinicId, Pageable pageable);

    Slice<Doctor> findAllBy(Pageable pageable);
}
