import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface DisponibiliteSpecialiste {
	idDisponibilite?: string;
	idSpecialiste?: string;
	jourSemaine?: number;
	/** ISO "HH:mm:ss", "HH:mm", ou tableau Jackson [h,m,s] */
	heureDebut?: string | number[] | Record<string, number>;
	heureFin?: string | number[] | Record<string, number>;
	dureeCreneau?: number;
	estActive?: boolean;
}

@Injectable({
	providedIn: 'root'
})
export class DisponibilitesSpecialisteService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<DisponibiliteSpecialiste[]> {
		return this.http.get<DisponibiliteSpecialiste[]>('/ws/disponibilite-specialiste/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as DisponibiliteSpecialiste[]))
		);
	}

	rechercher(id: string): Observable<DisponibiliteSpecialiste> {
		return this.http.get<DisponibiliteSpecialiste>(`/ws/disponibilite-specialiste/rechercher/${id}`);
	}

	enregistrer(dispo: DisponibiliteSpecialiste): Observable<DisponibiliteSpecialiste> {
		return this.http.post<DisponibiliteSpecialiste>('/ws/disponibilite-specialiste/enregistrer', dispo);
	}

	modifier(dispo: DisponibiliteSpecialiste): Observable<DisponibiliteSpecialiste> {
		return this.http.put<DisponibiliteSpecialiste>('/ws/disponibilite-specialiste/modifier', dispo);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/disponibilite-specialiste/supprimer/${id}`);
	}
}
