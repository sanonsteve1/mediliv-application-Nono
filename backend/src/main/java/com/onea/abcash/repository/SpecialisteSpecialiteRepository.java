package com.onea.abcash.repository;

import com.onea.abcash.domain.SpecialisteSpecialite;
import com.onea.abcash.domain.SpecialisteSpecialiteId;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
public interface SpecialisteSpecialiteRepository extends JpaRepository<SpecialisteSpecialite, SpecialisteSpecialiteId> {
}
