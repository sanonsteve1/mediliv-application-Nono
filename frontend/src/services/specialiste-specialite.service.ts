import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface SpecialisteSpecialite {
	idSpecialiste?: string;
	idSpecialite?: string;
}

@Injectable({
	providedIn: 'root'
})
export class SpecialisteSpecialiteService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<SpecialisteSpecialite[]> {
		return this.http.get<SpecialisteSpecialite[]>('/ws/specialiste-specialite/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as SpecialisteSpecialite[]))
		);
	}

	enregistrer(lien: SpecialisteSpecialite): Observable<SpecialisteSpecialite> {
		return this.http.post<SpecialisteSpecialite>('/ws/specialiste-specialite/enregistrer', lien);
	}

	supprimer(idSpecialiste: string, idSpecialite: string): Observable<void> {
		return this.http.delete<void>(`/ws/specialiste-specialite/supprimer/${idSpecialiste}/${idSpecialite}`);
	}
}
