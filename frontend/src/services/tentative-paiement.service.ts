import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface TentativePaiement {
	idTentative?: string;
	idPaiement?: string;
	numeroTentative?: number;
	reponsePrestataire?: string;
	statut?: string;
	dateTentative?: string;
}

@Injectable({
	providedIn: 'root'
})
export class TentativePaiementService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<TentativePaiement[]> {
		return this.http.get<TentativePaiement[]>('/ws/tentative-paiement/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as TentativePaiement[]))
		);
	}
}
