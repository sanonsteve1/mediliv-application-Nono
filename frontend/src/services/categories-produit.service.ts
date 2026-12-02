import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface CategorieProduit {
	idCategorie?: string;
	idCategorieParent?: string;
	nom?: string;
	description?: string;
	image?: string;
	estActive?: boolean;
	dateCreation?: string;
}

@Injectable({
	providedIn: 'root'
})
export class CategoriesProduitService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<CategorieProduit[]> {
		return this.http.get<CategorieProduit[]>('/ws/categorie-produit/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as CategorieProduit[]))
		);
	}

	enregistrer(categorie: CategorieProduit): Observable<CategorieProduit> {
		return this.http.post<CategorieProduit>('/ws/categorie-produit/enregistrer', categorie);
	}

	modifier(categorie: CategorieProduit): Observable<CategorieProduit> {
		return this.http.put<CategorieProduit>('/ws/categorie-produit/modifier', categorie);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/categorie-produit/supprimer/${id}`);
	}
}
