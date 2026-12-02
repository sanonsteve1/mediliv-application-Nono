import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface PointVente {
	idPointVente?: string;
	idPharmacie?: string;
	nom?: string;
	telephone?: string;
	adresse?: string;
	estActif?: boolean;
}

@Injectable({
	providedIn: 'root'
})
export class PointVenteService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<PointVente[]> {
		return this.http.get<PointVente[]>('/ws/point-vente/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as PointVente[]))
		);
	}
}
