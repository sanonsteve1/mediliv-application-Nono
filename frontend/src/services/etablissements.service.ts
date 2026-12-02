import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface TypeEtablissement {
	idType?: string;
	nom?: string;
	description?: string;
}

export interface EtablissementSante {
	idEtablissement?: string;
	idType?: string;
	nom?: string;
	telephone?: string;
	courriel?: string;
	adresse?: string;
	ville?: string;
	commune?: string;
	coordonnees?: string;
	horaires?: string;
	services?: string;
	statutValidation?: string;
	dateVerification?: string;
	dateCreation?: string;
}

@Injectable({
	providedIn: 'root'
})
export class EtablissementsService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<EtablissementSante[]> {
		return this.http.get<EtablissementSante[]>('/ws/etablissement-sante/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as EtablissementSante[]))
		);
	}

	rechercher(id: string): Observable<EtablissementSante> {
		return this.http.get<EtablissementSante>(`/ws/etablissement-sante/rechercher/${id}`);
	}

	enregistrer(etablissement: EtablissementSante): Observable<EtablissementSante> {
		return this.http.post<EtablissementSante>('/ws/etablissement-sante/enregistrer', etablissement);
	}

	modifier(etablissement: EtablissementSante): Observable<EtablissementSante> {
		return this.http.put<EtablissementSante>('/ws/etablissement-sante/modifier', etablissement);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/etablissement-sante/supprimer/${id}`);
	}

	listerTypes(): Observable<TypeEtablissement[]> {
		return this.http.get<TypeEtablissement[]>('/ws/type-etablissement/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as TypeEtablissement[]))
		);
	}
}
