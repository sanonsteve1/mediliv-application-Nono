import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {catchError, forkJoin, map, Observable, of} from 'rxjs';

/** Date renvoyée par l’API : ISO string ou timestamp epoch (secondes/ms). */
export type ApiDate = string | number;

export interface CommandeSummary {
	idCommande?: string;
	numeroCommande?: string;
	dateCommande?: ApiDate;
	montantTotal?: number;
	statutCommande?: string;
	modeReception?: string;
}

export interface PaiementSummary {
	montant?: number;
	statut?: string;
	datePaiement?: ApiDate;
	dateCreation?: ApiDate;
}

export interface LivraisonSummary {
	statutLivraison?: string;
	dateCreation?: ApiDate;
}

export interface PharmacieSummary {
	statut?: string;
	nom?: string;
	nomPharmacie?: string;
}

export interface RendezVousSummary {
	statut?: string;
	dateRendezVous?: ApiDate;
	numeroRendezVous?: string;
}

export interface StockSummary {
	idProduit?: string;
	quantiteDisponible?: number;
	seuilAlerte?: number;
}

export interface JournalSummary {
	action?: string;
	entite?: string;
	dateAction?: string;
	adresseIp?: string;
}

export interface UtilisateurSummary {
	idUtilisateur?: string;
	statut?: string;
}

export interface DashboardSnapshot {
	commandes: CommandeSummary[];
	paiements: PaiementSummary[];
	livraisons: LivraisonSummary[];
	pharmacies: PharmacieSummary[];
	rendezVous: RendezVousSummary[];
	stocks: StockSummary[];
	journal: JournalSummary[];
	utilisateurs: UtilisateurSummary[];
}

/**
 * Convertit une date API (ISO ou epoch secondes/ms) en millisecondes.
 * Jackson peut renvoyer OffsetDateTime en secondes fractionnaires (~1.7e9),
 * alors que `new Date(number)` attend des millisecondes.
 */
export function parseApiDate(value: ApiDate | null | undefined): number | null {
	if (value == null || value === '') {
		return null;
	}
	if (typeof value === 'number') {
		if (!Number.isFinite(value)) {
			return null;
		}
		// Epoch secondes (avec fraction nano éventuelle) vs millisecondes
		return value < 1_000_000_000_000 ? Math.round(value * 1000) : Math.round(value);
	}
	const trimmed = String(value).trim();
	if (!trimmed) {
		return null;
	}
	if (/^-?\d+(\.\d+)?$/.test(trimmed)) {
		return parseApiDate(Number(trimmed));
	}
	const time = new Date(trimmed).getTime();
	return Number.isNaN(time) ? null : time;
}

@Injectable({
	providedIn: 'root'
})
export class DashboardService {
	constructor(private readonly http: HttpClient) {}

	chargerVueGenerale(): Observable<DashboardSnapshot> {
		return forkJoin({
			commandes: this.lister<CommandeSummary>('/ws/commande/lister'),
			paiements: this.lister<PaiementSummary>('/ws/paiement/lister'),
			livraisons: this.lister<LivraisonSummary>('/ws/livraison/lister'),
			pharmacies: this.lister<PharmacieSummary>('/ws/pharmacie/lister'),
			rendezVous: this.lister<RendezVousSummary>('/ws/rendez-vous/lister'),
			stocks: this.lister<StockSummary>('/ws/stock-produit/lister'),
			journal: this.lister<JournalSummary>('/ws/journal-activite/lister'),
			// Clients uniquement (pas tous les utilisateurs : admin, employés, spécialistes…)
			utilisateurs: this.lister<UtilisateurSummary>('/ws/utilisateur/lister-clients')
		});
	}

	private lister<T>(url: string): Observable<T[]> {
		return this.http.get<T[]>(url).pipe(
			map((data) => (Array.isArray(data) ? data : [])),
			catchError(() => of([] as T[]))
		);
	}
}
