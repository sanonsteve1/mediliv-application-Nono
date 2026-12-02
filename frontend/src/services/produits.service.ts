import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface Produit {
	idProduit?: string;
	idCategorie?: string;
	idMarque?: string;
	reference?: string;
	codeBarres?: string;
	nom?: string;
	description?: string;
	composition?: string;
	conseilsUtilisation?: string;
	prixVente?: number;
	unite?: string;
	imagePrincipale?: string;
	estActif?: boolean;
	dateCreation?: string;
	dateModification?: string;
}

@Injectable({
	providedIn: 'root'
})
export class ProduitsService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<Produit[]> {
		return this.http.get<Produit[]>('/ws/produit/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as Produit[]))
		);
	}

	enregistrer(produit: Produit): Observable<Produit> {
		return this.http.post<Produit>('/ws/produit/enregistrer', produit);
	}

	modifier(produit: Produit): Observable<Produit> {
		return this.http.put<Produit>('/ws/produit/modifier', produit);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/produit/supprimer/${id}`);
	}
}
