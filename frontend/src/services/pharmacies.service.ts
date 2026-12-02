import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface Pharmacie {
	idPharmacie?: string;
	nomPharmacie?: string;
	numeroAgrement?: string;
	telephone?: string;
	courriel?: string;
	pays?: string;
	ville?: string;
	commune?: string;
	quartier?: string;
	adresse?: string;
	coordonnees?: string;
	horaires?: string;
	statut?: string;
	dateCreation?: string;
}

@Injectable({
	providedIn: 'root'
})
export class PharmaciesService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<Pharmacie[]> {
		return this.http.get<Pharmacie[]>('/ws/pharmacie/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as Pharmacie[]))
		);
	}

	rechercher(id: string): Observable<Pharmacie> {
		return this.http.get<Pharmacie>(`/ws/pharmacie/rechercher/${id}`);
	}

	enregistrer(pharmacie: Pharmacie): Observable<Pharmacie> {
		return this.http.post<Pharmacie>('/ws/pharmacie/enregistrer', pharmacie);
	}

	modifier(pharmacie: Pharmacie): Observable<Pharmacie> {
		return this.http.put<Pharmacie>('/ws/pharmacie/modifier', pharmacie);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/pharmacie/supprimer/${id}`);
	}
}
