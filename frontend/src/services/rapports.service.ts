import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, forkJoin, map, Observable, of} from 'rxjs';
import {Client} from './clients.service';
import {Commande} from './commandes.service';
import {LigneCommande} from './lignes-commande.service';
import {Paiement} from './paiements.service';
import {Produit} from './produits.service';

export interface CompteFidelite {
	idCompteFidelite?: string;
	idUtilisateur?: string;
	idProgrammeFidelite?: string;
	idNiveauFidelite?: string;
	numeroMembre?: string;
	soldePoints?: number;
	pointsEnAttente?: number;
	totalPointsGagnes?: number;
	totalPointsUtilises?: number;
	dateCreation?: string;
	dateModification?: string;
}

export interface RapportSnapshot {
	commandes: Commande[];
	paiements: Paiement[];
	clients: Client[];
	produits: Produit[];
	lignes: LigneCommande[];
	comptesFidelite: CompteFidelite[];
}

@Injectable({
	providedIn: 'root'
})
export class RapportsService {
	constructor(private readonly http: HttpClient) {}

	charger(): Observable<RapportSnapshot> {
		return forkJoin({
			commandes: this.lister<Commande>('/ws/commande/lister'),
			paiements: this.lister<Paiement>('/ws/paiement/lister'),
			clients: this.lister<Client>('/ws/utilisateur/lister-clients'),
			produits: this.lister<Produit>('/ws/produit/lister'),
			lignes: this.lister<LigneCommande>('/ws/ligne-commande/lister'),
			comptesFidelite: this.lister<CompteFidelite>('/ws/compte-fidelite/lister')
		});
	}

	private lister<T>(url: string): Observable<T[]> {
		return this.http.get<T[]>(url).pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as T[]))
		);
	}
}
