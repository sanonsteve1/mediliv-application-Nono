package com.onea.abcash.repository;

import com.onea.abcash.domain.JournalActivite;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
public interface JournalActiviteRepository extends JpaRepository<JournalActivite, UUID> {
}
