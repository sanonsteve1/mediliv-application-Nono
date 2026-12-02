package com.onea.abcash.repository;

import com.onea.abcash.domain.TentativePaiement;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
public interface TentativePaiementRepository extends JpaRepository<TentativePaiement, UUID> {
}
