import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface Marque {
	idMarque?: string;
	nom?: string;
	description?: string;
	logo?: string;
	dateCreation?: string;
}

@Injectable({
	providedIn: 'root'
})
export class MarquesService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<Marque[]> {
		return this.http.get<Marque[]>('/ws/marque/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as Marque[]))
		);
	}

	enregistrer(marque: Marque): Observable<Marque> {
		return this.http.post<Marque>('/ws/marque/enregistrer', marque);
	}

	modifier(marque: Marque): Observable<Marque> {
		return this.http.put<Marque>('/ws/marque/modifier', marque);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/marque/supprimer/${id}`);
	}
}
