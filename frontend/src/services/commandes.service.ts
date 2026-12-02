import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, map, Observable, of} from 'rxjs';

export interface Commande {
	idCommande?: string;
	numeroCommande?: string;
	idUtilisateur?: string;
	idAdresse?: string;
	idPointVente?: string;
	dateCommande?: string;
	sousTotal?: number;
	montantReduction?: number;
	fraisLivraison?: number;
	montantTotal?: number;
	modeReception?: string;
	statutCommande?: string;
	commentaire?: string;
}

@Injectable({
	providedIn: 'root'
})
export class CommandesService {
	constructor(private readonly http: HttpClient) {}

	lister(): Observable<Commande[]> {
		return this.http.get<Commande[]>('/ws/commande/lister').pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as Commande[]))
		);
	}

	enregistrer(commande: Commande): Observable<Commande> {
		return this.http.post<Commande>('/ws/commande/enregistrer', commande);
	}

	modifier(commande: Commande): Observable<Commande> {
		return this.http.put<Commande>('/ws/commande/modifier', commande);
	}

	supprimer(id: string): Observable<void> {
		return this.http.delete<void>(`/ws/commande/supprimer/${id}`);
	}
}
