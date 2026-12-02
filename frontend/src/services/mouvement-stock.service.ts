import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface MouvementStock {
	idMouvement?: string;
	idStock?: string;
	typeMouvement?: string;
	quantite?: number;
	reference?: string;
	motif?: string;
	idUtilisateur?: string;
	dateMouvement?: string;
}

@Injectable({
	providedIn: 'root'
})
export class MouvementStockService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<MouvementStock[]> {
		return this.http.get<MouvementStock[]>('/ws/mouvement-stock/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as MouvementStock[]))
		);
	}

	enregistrer(mouvement: MouvementStock): Observable<MouvementStock> {
		return this.http.post<MouvementStock>('/ws/mouvement-stock/enregistrer', mouvement);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/mouvement-stock/supprimer/${id}`);
	}
}
