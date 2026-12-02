import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface Livraison {
	idLivraison?: string;
	idCommande?: string;
	nomLivreur?: string;
	telephoneLivreur?: string;
	adresseLivraison?: string;
	coordonneesDestination?: string;
	frais?: number;
	statutLivraison?: string;
	datePriseEnCharge?: string;
	dateLivraison?: string;
	dateCreation?: string;
}

@Injectable({
	providedIn: 'root'
})
export class LivraisonsService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<Livraison[]> {
		return this.http.get<Livraison[]>('/ws/livraison/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as Livraison[]))
		);
	}

	enregistrer(livraison: Livraison): Observable<Livraison> {
		return this.http.post<Livraison>('/ws/livraison/enregistrer', livraison);
	}

	modifier(livraison: Livraison): Observable<Livraison> {
		return this.http.put<Livraison>('/ws/livraison/modifier', livraison);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/livraison/supprimer/${id}`);
	}
}
