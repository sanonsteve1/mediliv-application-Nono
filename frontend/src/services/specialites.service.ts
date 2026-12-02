import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface Specialite {
	idSpecialite?: string;
	nom?: string;
	description?: string;
	estActive?: boolean;
}

@Injectable({
	providedIn: 'root'
})
export class SpecialitesService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<Specialite[]> {
		return this.http.get<Specialite[]>('/ws/specialite/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as Specialite[]))
		);
	}

	rechercher(id: string): Observable<Specialite> {
		return this.http.get<Specialite>(`/ws/specialite/rechercher/${id}`);
	}

	enregistrer(specialite: Specialite): Observable<Specialite> {
		return this.http.post<Specialite>('/ws/specialite/enregistrer', specialite);
	}

	modifier(specialite: Specialite): Observable<Specialite> {
		return this.http.put<Specialite>('/ws/specialite/modifier', specialite);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/specialite/supprimer/${id}`);
	}
}
