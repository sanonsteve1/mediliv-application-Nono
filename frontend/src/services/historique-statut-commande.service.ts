import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface HistoriqueStatutCommande {
	idHistorique?: string;
	idCommande?: string;
	ancienStatut?: string;
	nouveauStatut?: string;
	commentaire?: string;
	idUtilisateur?: string;
	dateChangement?: string;
}

@Injectable({
	providedIn: 'root'
})
export class HistoriqueStatutCommandeService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<HistoriqueStatutCommande[]> {
		return this.http.get<HistoriqueStatutCommande[]>('/ws/historique-statut-commande/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as HistoriqueStatutCommande[]))
		);
	}
}
