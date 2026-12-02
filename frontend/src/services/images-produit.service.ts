import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface ImageProduit {
	idImage?: string;
	idProduit?: string;
	urlImage?: string;
	ordreAffichage?: number;
	estPrincipale?: boolean;
}

@Injectable({
	providedIn: 'root'
})
export class ImagesProduitService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<ImageProduit[]> {
		return this.http.get<ImageProduit[]>('/ws/image-produit/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as ImageProduit[]))
		);
	}

	enregistrer(image: ImageProduit): Observable<ImageProduit> {
		return this.http.post<ImageProduit>('/ws/image-produit/enregistrer', image);
	}

	modifier(image: ImageProduit): Observable<ImageProduit> {
		return this.http.put<ImageProduit>('/ws/image-produit/modifier', image);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/image-produit/supprimer/${id}`);
	}
}
