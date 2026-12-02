package com.onea.abcash.repository;

import com.onea.abcash.domain.TransactionFidelite;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.UUID;
import java.util.Optional;

@Repository
public interface TransactionFideliteRepository extends JpaRepository<TransactionFidelite, UUID> {

    Optional<TransactionFidelite> findByCleIdempotence(String cleIdempotence);
}
