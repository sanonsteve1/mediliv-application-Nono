import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface Paiement {
	idPaiement?: string;
	idCommande?: string;
	referencePaiement?: string;
	modePaiement?: string;
	montant?: number;
	statut?: string;
	datePaiement?: string;
	referenceExterne?: string;
	dateCreation?: string;
}

@Injectable({
	providedIn: 'root'
})
export class PaiementsService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<Paiement[]> {
		return this.http.get<Paiement[]>('/ws/paiement/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as Paiement[]))
		);
	}

	enregistrer(paiement: Paiement): Observable<Paiement> {
		return this.http.post<Paiement>('/ws/paiement/enregistrer', paiement);
	}

	modifier(paiement: Paiement): Observable<Paiement> {
		return this.http.put<Paiement>('/ws/paiement/modifier', paiement);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/paiement/supprimer/${id}`);
	}
}
