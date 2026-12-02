import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface Client {
	idUtilisateur?: string;
	nom?: string;
	prenom?: string;
	telephone?: string;
	courriel?: string;
	motDePasse?: string;
	photo?: string;
	dateNaissance?: string;
	sexe?: string;
	statut?: string;
	dateCreation?: string;
	dateModification?: string;
}

@Injectable({
	providedIn: 'root'
})
export class ClientsService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<Client[]> {
		return this.http.get<Client[]>('/ws/utilisateur/lister-clients').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as Client[]))
		);
	}

	rechercher(id: string): Observable<Client> {
		return this.http.get<Client>(`/ws/utilisateur/rechercher/${id}`);
	}

	enregistrer(client: Client): Observable<Client> {
		return this.http.post<Client>('/ws/utilisateur/enregistrer', client);
	}

	modifier(client: Client): Observable<Client> {
		return this.http.put<Client>('/ws/utilisateur/modifier', client);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/utilisateur/supprimer/${id}`);
	}
}
