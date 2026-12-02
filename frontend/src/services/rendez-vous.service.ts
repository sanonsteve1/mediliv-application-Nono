import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface RendezVous {
	idRendezVous?: string;
	numeroRendezVous?: string;
	idUtilisateur?: string;
	idSpecialiste?: string;
	dateRendezVous?: string;
	heureDebut?: string | number[] | Record<string, number>;
	heureFin?: string | number[] | Record<string, number>;
	motif?: string;
	modeConsultation?: string;
	statut?: string;
	montant?: number;
	dateCreation?: string;
	dateModification?: string;
}

@Injectable({
	providedIn: 'root'
})
export class RendezVousService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<RendezVous[]> {
		return this.http.get<RendezVous[]>('/ws/rendez-vous/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as RendezVous[]))
		);
	}

	rechercher(id: string): Observable<RendezVous> {
		return this.http.get<RendezVous>(`/ws/rendez-vous/rechercher/${id}`);
	}

	enregistrer(rdv: RendezVous): Observable<RendezVous> {
		return this.http.post<RendezVous>('/ws/rendez-vous/enregistrer', rdv);
	}

	modifier(rdv: RendezVous): Observable<RendezVous> {
		return this.http.put<RendezVous>('/ws/rendez-vous/modifier', rdv);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/rendez-vous/supprimer/${id}`);
	}
}
