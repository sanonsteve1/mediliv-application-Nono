import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface SuiviLivraison {
	idSuivi?: string;
	idLivraison?: string;
	statut?: string;
	coordonnees?: string;
	commentaire?: string;
	dateSuivi?: string;
}

@Injectable({
	providedIn: 'root'
})
export class SuiviLivraisonsService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<SuiviLivraison[]> {
		return this.http.get<SuiviLivraison[]>('/ws/suivi-livraison/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as SuiviLivraison[]))
		);
	}

	enregistrer(suivi: SuiviLivraison): Observable<SuiviLivraison> {
		return this.http.post<SuiviLivraison>('/ws/suivi-livraison/enregistrer', suivi);
	}

	modifier(suivi: SuiviLivraison): Observable<SuiviLivraison> {
		return this.http.put<SuiviLivraison>('/ws/suivi-livraison/modifier', suivi);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/suivi-livraison/supprimer/${id}`);
	}
}
