import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface Specialiste {
	idSpecialiste?: string;
	idUtilisateur?: string;
	numeroOrdre?: string;
	biographie?: string;
	experience?: number;
	tarifConsultation?: number;
	photo?: string;
	statutValidation?: string;
	estActif?: boolean;
	dateCreation?: string;
	dateModification?: string;
}

export interface UtilisateurOption {
	idUtilisateur?: string;
	nom?: string;
	prenom?: string;
	telephone?: string;
	courriel?: string;
}

@Injectable({
	providedIn: 'root'
})
export class SpecialistesService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<Specialiste[]> {
		return this.http.get<Specialiste[]>('/ws/specialiste/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as Specialiste[]))
		);
	}

	rechercher(id: string): Observable<Specialiste> {
		return this.http.get<Specialiste>(`/ws/specialiste/rechercher/${id}`);
	}

	enregistrer(specialiste: Specialiste): Observable<Specialiste> {
		return this.http.post<Specialiste>('/ws/specialiste/enregistrer', specialiste);
	}

	modifier(specialiste: Specialiste): Observable<Specialiste> {
		return this.http.put<Specialiste>('/ws/specialiste/modifier', specialiste);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/specialiste/supprimer/${id}`);
	}

	listerUtilisateurs(): Observable<UtilisateurOption[]> {
		return this.http.get<UtilisateurOption[]>('/ws/utilisateur/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as UtilisateurOption[]))
		);
	}
}
