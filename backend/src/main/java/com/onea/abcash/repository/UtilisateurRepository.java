package com.onea.abcash.repository;

import com.onea.abcash.domain.Utilisateur;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface UtilisateurRepository extends JpaRepository<Utilisateur, UUID> {

	Optional<Utilisateur> findByTelephone(String telephone);

	@Query(value = """
			SELECT u.*
			FROM utilisateur u
			INNER JOIN utilisateur_role ur ON ur.id_utilisateur = u.id_utilisateur
			INNER JOIN role r ON r.id_role = ur.id_role
			WHERE r.nom_role = :nomRole
			ORDER BY u.date_creation DESC
			""", nativeQuery = true)
	List<Utilisateur> findByNomRole(@Param("nomRole") String nomRole);
}
