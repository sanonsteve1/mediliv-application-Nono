package com.onea.abcash.repository;

import com.onea.abcash.domain.PersonnelPharmacie;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
public interface PersonnelPharmacieRepository extends JpaRepository<PersonnelPharmacie, UUID> {
}
