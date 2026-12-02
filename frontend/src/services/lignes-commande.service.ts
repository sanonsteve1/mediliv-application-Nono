import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface LigneCommande {
	idLigneCommande?: string;
	idCommande?: string;
	idProduit?: string;
	designationProduit?: string;
	quantite?: number;
	prixUnitaire?: number;
	montantLigne?: number;
}

@Injectable({
	providedIn: 'root'
})
export class LignesCommandeService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<LigneCommande[]> {
		return this.http.get<LigneCommande[]>('/ws/ligne-commande/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as LigneCommande[]))
		);
	}

	enregistrer(ligne: LigneCommande): Observable<LigneCommande> {
		return this.http.post<LigneCommande>('/ws/ligne-commande/enregistrer', ligne);
	}

	modifier(ligne: LigneCommande): Observable<LigneCommande> {
		return this.http.put<LigneCommande>('/ws/ligne-commande/modifier', ligne);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/ligne-commande/supprimer/${id}`);
	}
}
