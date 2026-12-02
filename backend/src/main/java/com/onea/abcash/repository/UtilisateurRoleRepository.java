package com.onea.abcash.repository;

import com.onea.abcash.domain.UtilisateurRole;
import com.onea.abcash.domain.UtilisateurRoleId;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface UtilisateurRoleRepository extends JpaRepository<UtilisateurRole, UtilisateurRoleId> {

	List<UtilisateurRole> findByIdUtilisateur(UUID idUtilisateur);

	@Query(value = """
			SELECT r.nom_role
			FROM role r
			INNER JOIN utilisateur_role ur ON ur.id_role = r.id_role
			WHERE ur.id_utilisateur = :idUtilisateur
			""", nativeQuery = true)
	List<String> findNomRolesByIdUtilisateur(@Param("idUtilisateur") UUID idUtilisateur);
}
