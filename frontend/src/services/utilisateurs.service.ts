import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface UtilisateurAdmin {
	idUtilisateur?: string;
	nom?: string;
	prenom?: string;
	telephone?: string;
	courriel?: string;
	motDePasse?: string;
	photo?: string;
	dateNaissance?: string;
	sexe?: string;
	statut?: string;
	dateCreation?: string;
	dateModification?: string;
}

export interface RoleApp {
	idRole?: string;
	nomRole?: string;
	description?: string;
}

export interface UtilisateurRole {
	idUtilisateur?: string;
	idRole?: string;
	dateAttribution?: string;
}

@Injectable({
	providedIn: 'root'
})
export class UtilisateursService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<UtilisateurAdmin[]> {
		return this.http.get<UtilisateurAdmin[]>('/ws/utilisateur/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as UtilisateurAdmin[]))
		);
	}

	rechercher(id: string): Observable<UtilisateurAdmin> {
		return this.http.get<UtilisateurAdmin>(`/ws/utilisateur/rechercher/${id}`);
	}

	enregistrer(utilisateur: UtilisateurAdmin): Observable<UtilisateurAdmin> {
		return this.http.post<UtilisateurAdmin>('/ws/utilisateur/enregistrer', utilisateur);
	}

	modifier(utilisateur: UtilisateurAdmin): Observable<UtilisateurAdmin> {
		return this.http.put<UtilisateurAdmin>('/ws/utilisateur/modifier', utilisateur);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/utilisateur/supprimer/${id}`);
	}

	attribuerRole(idUtilisateur: string, nomRole: string): Observable<void> {
		return this.http.post<void>('/ws/utilisateur/attribuer-role', {idUtilisateur, nomRole});
	}

	listerRoles(): Observable<RoleApp[]> {
		return this.http.get<RoleApp[]>('/ws/role/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as RoleApp[]))
		);
	}

	enregistrerRole(role: RoleApp): Observable<RoleApp> {
		return this.http.post<RoleApp>('/ws/role/enregistrer', role);
	}

	modifierRole(role: RoleApp): Observable<RoleApp> {
		return this.http.put<RoleApp>('/ws/role/modifier', role);
	}

	supprimerRole(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/role/supprimer/${id}`);
	}

	listerAutorisations(): Observable<UtilisateurRole[]> {
		return this.http.get<UtilisateurRole[]>('/ws/utilisateur-role/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as UtilisateurRole[]))
		);
	}

	enregistrerAutorisation(lien: UtilisateurRole): Observable<UtilisateurRole> {
		return this.http.post<UtilisateurRole>('/ws/utilisateur-role/enregistrer', lien);
	}

	supprimerAutorisation(idUtilisateur: string, idRole: string): Observable<void> {
		return this.http.delete<void>(`/ws/utilisateur-role/supprimer/${idUtilisateur}/${idRole}`);
	}
}
