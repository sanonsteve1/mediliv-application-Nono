import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface StockProduit {
	idStock?: string;
	idProduit?: string;
	idPointVente?: string;
	quantiteDisponible?: number;
	quantiteReservee?: number;
	seuilAlerte?: number;
	dateModification?: string;
}

@Injectable({
	providedIn: 'root'
})
export class StockProduitService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<StockProduit[]> {
		return this.http.get<StockProduit[]>('/ws/stock-produit/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as StockProduit[]))
		);
	}

	enregistrer(stock: StockProduit): Observable<StockProduit> {
		return this.http.post<StockProduit>('/ws/stock-produit/enregistrer', stock);
	}

	modifier(stock: StockProduit): Observable<StockProduit> {
		return this.http.put<StockProduit>('/ws/stock-produit/modifier', stock);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/stock-produit/supprimer/${id}`);
	}
}
