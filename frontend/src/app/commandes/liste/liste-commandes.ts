import {CommonModule} from '@angular/common';
import {Component, OnInit} from '@angular/core';
import {FormsModule} from '@angular/forms';
import {ActivatedRoute} from '@angular/router';
import {forkJoin, Observable, of, switchMap} from 'rxjs';
import {ConfirmationService, MessageService} from 'primeng/api';
import {ButtonModule} from 'primeng/button';
import {ConfirmDialogModule} from 'primeng/confirmdialog';
import {DialogModule} from 'primeng/dialog';
import {IconFieldModule} from 'primeng/iconfield';
import {InputIconModule} from 'primeng/inputicon';
import {InputNumberModule} from 'primeng/inputnumber';
import {InputTextModule} from 'primeng/inputtext';
import {SelectModule} from 'primeng/select';
import {TableModule} from 'primeng/table';
import {TextareaModule} from 'primeng/textarea';
import {ToastModule} from 'primeng/toast';
import {Client, ClientsService} from '../../../services/clients.service';
import {annuaireClients, libelleClientCommande} from '../../shared/client-commande';
import {Commande, CommandesService} from '../../../services/commandes.service';
import {
	HistoriqueStatutCommande,
	HistoriqueStatutCommandeService
} from '../../../services/historique-statut-commande.service';
import {LigneCommande, LignesCommandeService} from '../../../services/lignes-commande.service';
import {PointVente, PointVenteService} from '../../../services/point-vente.service';
import {Produit, ProduitsService} from '../../../services/produits.service';

type CommandesMode = 'toutes' | 'attente' | 'confirmees' | 'preparation' | 'livrees' | 'annulees';

interface KpiCard {
	label: string;
	value: string;
	icon: string;
	tone: 'blue' | 'lime' | 'orange' | 'teal';
}

interface OptionItem {
	label: string;
	value: string | null;
}

interface CommandeLigne extends Commande {
	clientLibelle?: string;
	pointVenteLibelle?: string;
	statutNormalise?: string;
}

interface LigneBrouillon extends LigneCommande {
	_key?: string;
}

const STATUTS_PAR_MODE: Record<Exclude<CommandesMode, 'toutes'>, string[]> = {
	attente: ['EN_ATTENTE'],
	confirmees: ['CONFIRMEE', 'CONFIRME'],
	preparation: ['EN_PREPARATION'],
	livrees: ['LIVREE', 'LIVRE'],
	annulees: ['ANNULEE', 'ANNULE']
};

const TRANSITIONS_STATUT: Record<string, string[]> = {
	EN_ATTENTE: ['CONFIRMEE', 'ANNULEE'],
	CONFIRMEE: ['EN_PREPARATION', 'ANNULEE'],
	EN_PREPARATION: ['EN_COURS_DE_LIVRAISON', 'LIVREE', 'ANNULEE'],
	EN_COURS_DE_LIVRAISON: ['LIVREE']
};

@Component({
	selector: 'app-liste-commandes',
	standalone: true,
	imports: [
		CommonModule,
		FormsModule,
		TableModule,
		ButtonModule,
		InputTextModule,
		InputNumberModule,
		TextareaModule,
		IconFieldModule,
		InputIconModule,
		SelectModule,
		DialogModule,
		ToastModule,
		ConfirmDialogModule
	],
	providers: [MessageService, ConfirmationService],
	templateUrl: './liste-commandes.html',
	styleUrl: './liste-commandes.scss'
})
export class ListeCommandes implements OnInit {
	mode: CommandesMode = 'toutes';
	loading = true;
	saving = false;
	commandes: CommandeLigne[] = [];
	commandesFiltres: CommandeLigne[] = [];
	lignesCommande: LigneCommande[] = [];
	historiques: HistoriqueStatutCommande[] = [];
	clients: Client[] = [];
	pointsVente: PointVente[] = [];
	produits: Produit[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	filtreStatut: string | null = null;
	filtreModeReception: string | null = null;
	filtrePointVente: string | null = null;
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: Commande = this.nouveauFormulaire();
	draftLignes: LigneBrouillon[] = [];
	lignesOriginalesIds: string[] = [];
	recapVisible = false;
	recap: CommandeLigne | null = null;
	recapLignes: LigneCommande[] = [];
	recapHistoriques: HistoriqueStatutCommande[] = [];

	statutFilterOptions: OptionItem[] = [
		{label: 'Tous les statuts', value: null},
		{label: 'En attente', value: 'EN_ATTENTE'},
		{label: 'Confirmée', value: 'CONFIRMEE'},
		{label: 'En préparation', value: 'EN_PREPARATION'},
		{label: 'En cours de livraison', value: 'EN_COURS_DE_LIVRAISON'},
		{label: 'Livrée', value: 'LIVREE'},
		{label: 'Annulée', value: 'ANNULEE'}
	];

	readonly modeReceptionFilterOptions: OptionItem[] = [
		{label: 'Tous les modes', value: null},
		{label: 'Livraison', value: 'LIVRAISON'},
		{label: 'Retrait', value: 'RETRAIT'}
	];

	readonly modeReceptionFormOptions: OptionItem[] = [
		{label: 'Livraison', value: 'LIVRAISON'},
		{label: 'Retrait', value: 'RETRAIT'}
	];

	clientFormOptions: OptionItem[] = [];
	pointVenteFilterOptions: OptionItem[] = [{label: 'Tous les points de vente', value: null}];
	pointVenteFormOptions: OptionItem[] = [];
	produitFormOptions: OptionItem[] = [];

	constructor(
		private readonly route: ActivatedRoute,
		private readonly commandesService: CommandesService,
		private readonly lignesService: LignesCommandeService,
		private readonly historiqueService: HistoriqueStatutCommandeService,
		private readonly clientsService: ClientsService,
		private readonly pointVenteService: PointVenteService,
		private readonly produitsService: ProduitsService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		this.route.data.subscribe((data) => {
			this.mode = (data['mode'] as CommandesMode) || 'toutes';
			this.filtreStatut = null;
			this.recherche = '';
			this.filtreModeReception = null;
			this.filtrePointVente = null;
			this.charger();
		});
	}

	get titrePage(): string {
		switch (this.mode) {
			case 'attente':
				return 'Commandes en attente';
			case 'confirmees':
				return 'Commandes confirmées';
			case 'preparation':
				return 'Commandes en préparation';
			case 'livrees':
				return 'Commandes livrées';
			case 'annulees':
				return 'Commandes annulées';
			default:
				return 'Toutes les commandes';
		}
	}

	get sousTitrePage(): string {
		switch (this.mode) {
			case 'attente':
				return 'Commandes à valider avant confirmation.';
			case 'confirmees':
				return 'Commandes validées, prêtes pour la préparation.';
			case 'preparation':
				return 'Commandes en cours de préparation au point de vente.';
			case 'livrees':
				return 'Historique des commandes livrées.';
			case 'annulees':
				return 'Commandes annulées.';
			default:
				return 'Vue consolidée avec suivi du chiffre d’affaires et des statuts.';
		}
	}

	get peutCreer(): boolean {
		return this.mode === 'toutes' || this.mode === 'attente';
	}

	get editionListeBloquee(): boolean {
		return this.mode === 'livrees' || this.mode === 'annulees';
	}

	get statutFiltreVisible(): boolean {
		return this.mode === 'toutes';
	}

	get dialogTitre(): string {
		return this.dialogMode === 'create' ? 'Nouvelle commande' : 'Modifier la commande';
	}

	get dialogSousTitre(): string {
		return this.dialogMode === 'create'
			? 'Saisissez l’en-tête, les lignes et les montants.'
			: 'Mettez à jour les informations et les lignes de la commande.';
	}

	get transitionsContextuelles(): string[] {
		const statut = this.normaliserStatut(this.form.statutCommande || this.recap?.statutCommande);
		return TRANSITIONS_STATUT[statut] || [];
	}

	charger(): void {
		this.loading = true;
		forkJoin({
			commandes: this.commandesService.lister(),
			lignes: this.lignesService.lister(),
			clients: this.clientsService.lister(),
			pointsVente: this.pointVenteService.lister(),
			produits: this.produitsService.lister(),
			historiques: this.historiqueService.lister()
		}).subscribe({
			next: ({commandes, lignes, clients, pointsVente, produits, historiques}) => {
				this.lignesCommande = lignes;
				this.historiques = historiques;
				this.clients = clients;
				this.pointsVente = pointsVente;
				this.produits = produits;

				const clientMap = annuaireClients(clients);
				const pdvMap = new Map(pointsVente.map((p) => [p.idPointVente || '', p.nom || 'Point de vente']));

				this.clientFormOptions = clients.map((c) => ({
					label: [c.prenom, c.nom].filter(Boolean).join(' ').trim() || c.courriel || 'Client',
					value: c.idUtilisateur || null
				}));
				this.pointVenteFilterOptions = [
					{label: 'Tous les points de vente', value: null},
					...pointsVente.map((p) => ({label: p.nom || 'Point de vente', value: p.idPointVente || null}))
				];
				this.pointVenteFormOptions = this.pointVenteFilterOptions.slice(1);
				this.produitFormOptions = produits.map((p) => ({
					label: p.nom || p.reference || 'Produit',
					value: p.idProduit || null
				}));

				this.commandes = commandes.map((cmd) => ({
					...cmd,
					clientLibelle: libelleClientCommande(cmd, clientMap),
					pointVenteLibelle: pdvMap.get(cmd.idPointVente || '') || '-',
					statutNormalise: this.normaliserStatut(cmd.statutCommande)
				}));

				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.commandes = [];
				this.commandesFiltres = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les commandes.'
				});
			}
		});
	}

	onFiltreChange(): void {
		this.appliquerFiltres();
	}

	onRechercheChange(): void {
		this.appliquerFiltres();
	}

	reinitialiserFiltres(): void {
		this.recherche = '';
		this.filtreStatut = null;
		this.filtreModeReception = null;
		this.filtrePointVente = null;
		this.appliquerFiltres();
	}

	ouvrirCreation(): void {
		this.dialogMode = 'create';
		this.form = this.nouveauFormulaire();
		this.draftLignes = [this.nouvelleLigneBrouillon()];
		this.lignesOriginalesIds = [];
		this.recalculerMontants();
		this.dialogVisible = true;
	}

	ouvrirDetail(commande: CommandeLigne): void {
		if (this.editionListeBloquee) return;
		this.dialogMode = 'detail';
		this.form = {...commande};
		const lignes = this.lignesCommande.filter((l) => l.idCommande === commande.idCommande);
		this.draftLignes =
			lignes.length > 0
				? lignes.map((l) => ({...l, _key: l.idLigneCommande}))
				: [this.nouvelleLigneBrouillon()];
		this.lignesOriginalesIds = lignes.map((l) => l.idLigneCommande!).filter(Boolean);
		this.recalculerMontants();
		this.dialogVisible = true;
	}

	ouvrirRecap(commande: CommandeLigne): void {
		this.recap = commande;
		this.recapLignes = this.lignesCommande.filter((l) => l.idCommande === commande.idCommande);
		this.recapHistoriques = this.historiques
			.filter((h) => h.idCommande === commande.idCommande)
			.sort((a, b) => this.historiqueTime(b) - this.historiqueTime(a));
		this.recapVisible = true;
	}

	fermerRecap(): void {
		this.recapVisible = false;
		this.recap = null;
		this.recapLignes = [];
		this.recapHistoriques = [];
	}

	modifierDepuisRecap(): void {
		if (!this.recap || this.editionListeBloquee) return;
		const cmd = this.recap;
		this.fermerRecap();
		this.ouvrirDetail(cmd);
	}

	fermerDialog(): void {
		if (this.saving) return;
		this.dialogVisible = false;
	}

	ajouterLigne(): void {
		this.draftLignes = [...this.draftLignes, this.nouvelleLigneBrouillon()];
	}

	retirerLigne(index: number): void {
		if (this.draftLignes.length <= 1) {
			this.draftLignes = [this.nouvelleLigneBrouillon()];
		} else {
			this.draftLignes = this.draftLignes.filter((_, i) => i !== index);
		}
		this.recalculerMontants();
	}

	onProduitLigneChange(ligne: LigneBrouillon): void {
		if (!ligne.idProduit) {
			ligne.prixUnitaire = 0;
			ligne.montantLigne = 0;
			this.recalculerMontants();
			return;
		}
		const produit = this.produits.find((p) => p.idProduit === ligne.idProduit);
		ligne.prixUnitaire = Number(produit?.prixVente ?? 0);
		ligne.designationProduit = produit?.nom || produit?.reference || ligne.designationProduit;
		this.mettreAJourMontantLigne(ligne);
	}

	onQuantiteOuPrixChange(ligne: LigneBrouillon): void {
		this.mettreAJourMontantLigne(ligne);
	}

	recalculerMontants(): void {
		for (const ligne of this.draftLignes) {
			const quantite = Number(ligne.quantite ?? 0);
			const prix = Number(ligne.prixUnitaire ?? 0);
			ligne.montantLigne = quantite * prix;
		}
		this.mettreAJourTotauxEntete();
	}

	peutSupprimer(commande: CommandeLigne): boolean {
		return this.normaliserStatut(commande.statutCommande) === 'EN_ATTENTE';
	}

	enregistrer(): void {
		if (!this.form.idUtilisateur || !this.form.idPointVente || !this.form.modeReception) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champs requis',
				detail: 'Client, point de vente et mode de réception sont obligatoires.'
			});
			return;
		}

		const lignesValides = this.draftLignes.filter((l) => l.idProduit && Number(l.quantite ?? 0) > 0);
		if (lignesValides.length === 0) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Lignes requises',
				detail: 'Ajoutez au moins une ligne produit avec une quantité.'
			});
			return;
		}

		this.recalculerMontants();
		const payload: Commande = {
			...this.form,
			sousTotal: Number(this.form.sousTotal ?? 0),
			montantReduction: Number(this.form.montantReduction ?? 0),
			fraisLivraison: Number(this.form.fraisLivraison ?? 0),
			montantTotal: Number(this.form.montantTotal ?? 0)
		};

		this.saving = true;
		if (this.dialogMode === 'create') {
			payload.numeroCommande = payload.numeroCommande || `CMD-${Date.now()}`;
			payload.statutCommande = 'EN_ATTENTE';
			payload.dateCommande = payload.dateCommande || new Date().toISOString();

			this.commandesService
				.enregistrer(payload)
				.pipe(
					switchMap((saved) => {
						const idCommande = saved.idCommande!;
						const ops = lignesValides.map((l) =>
							this.lignesService.enregistrer(this.payloadLigne(l, idCommande))
						);
						return ops.length ? forkJoin(ops) : of([]);
					})
				)
				.subscribe({
					next: () => this.finaliserSauvegarde('create'),
					error: () => this.echecSauvegarde('create')
				});
		} else {
			this.commandesService
				.modifier(payload)
				.pipe(
					switchMap((saved) => {
						const idCommande = saved.idCommande || payload.idCommande!;
						const ops: Observable<unknown>[] = [];
						const idsDraft = new Set(
							lignesValides.map((l) => l.idLigneCommande).filter((id): id is string => !!id)
						);
						for (const id of this.lignesOriginalesIds) {
							if (!idsDraft.has(id)) {
								ops.push(this.lignesService.supprimer(id));
							}
						}
						for (const l of lignesValides) {
							const lignePayload = this.payloadLigne(l, idCommande);
							if (l.idLigneCommande) {
								ops.push(this.lignesService.modifier(lignePayload));
							} else {
								ops.push(this.lignesService.enregistrer(lignePayload));
							}
						}
						return ops.length ? forkJoin(ops) : of(null);
					})
				)
				.subscribe({
					next: () => this.finaliserSauvegarde('detail'),
					error: () => this.echecSauvegarde('detail')
				});
		}
	}

	appliquerTransition(nouveauStatut: string, source: 'form' | 'recap' = 'form'): void {
		const base = source === 'recap' ? this.recap : ({...this.form} as CommandeLigne);
		if (!base?.idCommande) return;

		const payload: Commande = {
			...base,
			statutCommande: nouveauStatut
		};

		this.saving = true;
		this.commandesService.modifier(payload).subscribe({
			next: () => {
				this.saving = false;
				if (source === 'recap') {
					this.fermerRecap();
				} else {
					this.dialogVisible = false;
				}
				this.messageService.add({
					severity: 'success',
					summary: 'Statut mis à jour',
					detail: `La commande est passée au statut « ${this.libelleStatut(nouveauStatut)} ».`
				});
				this.charger();
			},
			error: () => {
				this.saving = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de modifier le statut.'
				});
			}
		});
	}

	supprimer(commande: CommandeLigne): void {
		if (!commande.idCommande) return;
		if (this.normaliserStatut(commande.statutCommande) !== 'EN_ATTENTE') return;

		this.confirmationService.confirm({
			header: 'Supprimer la commande',
			message: `Supprimer la commande ${commande.numeroCommande || ''} ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.commandesService.supprimer(commande.idCommande!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimée',
							detail: 'La commande a été supprimée.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer la commande.'
						});
					}
				});
			}
		});
	}

	libelleProduitRecap(ligne: LigneCommande): string {
		if (ligne.designationProduit) return ligne.designationProduit;
		const produit = this.produits.find((p) => p.idProduit === ligne.idProduit);
		return produit?.nom || produit?.reference || '-';
	}

	formatMoney(value?: number): string {
		return new Intl.NumberFormat('fr-FR', {style: 'currency', currency: 'XOF'}).format(Number(value ?? 0));
	}

	formaterDate(valeur?: string): string {
		if (!valeur) return '-';
		const numerique = Number(valeur);
		const date =
			Number.isFinite(numerique) && !String(valeur).includes('-')
				? new Date(numerique < 1_000_000_000_000 ? numerique * 1000 : numerique)
				: new Date(valeur);
		if (Number.isNaN(date.getTime())) return String(valeur);
		return new Intl.DateTimeFormat('fr-FR', {dateStyle: 'short', timeStyle: 'short'}).format(date);
	}

	libelleStatut(statut?: string): string {
		switch (this.normaliserStatut(statut)) {
			case 'EN_ATTENTE':
				return 'En attente';
			case 'CONFIRMEE':
				return 'Confirmée';
			case 'EN_PREPARATION':
				return 'En préparation';
			case 'EN_COURS_DE_LIVRAISON':
				return 'En cours de livraison';
			case 'LIVREE':
				return 'Livrée';
			case 'ANNULEE':
				return 'Annulée';
			default:
				return statut || '-';
		}
	}

	classeStatut(statut?: string): string {
		switch (this.normaliserStatut(statut)) {
			case 'EN_ATTENTE':
				return 'warn';
			case 'CONFIRMEE':
			case 'EN_PREPARATION':
				return 'ok';
			case 'EN_COURS_DE_LIVRAISON':
				return 'warn';
			case 'LIVREE':
				return 'ok';
			case 'ANNULEE':
				return 'muted';
			default:
				return 'muted';
		}
	}

	libelleMode(mode?: string): string {
		if (!mode) return '-';
		if (mode.toUpperCase() === 'LIVRAISON') return 'Livraison';
		if (mode.toUpperCase() === 'RETRAIT') return 'Retrait';
		return mode;
	}

	transitionsPour(commande?: Commande | null): string[] {
		if (!commande) return [];
		return TRANSITIONS_STATUT[this.normaliserStatut(commande.statutCommande)] || [];
	}

	private finaliserSauvegarde(mode: 'create' | 'detail'): void {
		this.saving = false;
		this.dialogVisible = false;
		this.messageService.add({
			severity: 'success',
			summary: 'Succès',
			detail: mode === 'create' ? 'Commande créée avec succès.' : 'Commande mise à jour avec succès.'
		});
		this.charger();
	}

	private echecSauvegarde(mode: 'create' | 'detail'): void {
		this.saving = false;
		this.messageService.add({
			severity: 'error',
			summary: 'Erreur',
			detail: mode === 'create' ? 'Impossible de créer la commande.' : 'Impossible de mettre à jour la commande.'
		});
	}

	private payloadLigne(ligne: LigneBrouillon, idCommande: string): LigneCommande {
		const quantite = Number(ligne.quantite ?? 0);
		const prixUnitaire = Number(ligne.prixUnitaire ?? 0);
		return {
			...ligne,
			idCommande,
			quantite,
			prixUnitaire,
			montantLigne: quantite * prixUnitaire,
			designationProduit: ligne.designationProduit || this.libelleProduitRecap(ligne)
		};
	}

	private mettreAJourMontantLigne(ligne: LigneBrouillon): void {
		const quantite = Number(ligne.quantite ?? 0);
		const prix = Number(ligne.prixUnitaire ?? 0);
		ligne.montantLigne = quantite * prix;
		this.mettreAJourTotauxEntete();
	}

	private mettreAJourTotauxEntete(): void {
		const sousTotal = this.draftLignes.reduce((acc, l) => acc + Number(l.montantLigne ?? 0), 0);
		this.form.sousTotal = sousTotal;
		const reduction = Number(this.form.montantReduction ?? 0);
		const frais = Number(this.form.fraisLivraison ?? 0);
		this.form.montantTotal = Math.max(0, sousTotal - reduction + frais);
	}

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.commandesFiltres = this.commandes.filter((cmd) => {
			if (!this.correspondMode(cmd)) return false;

			const statutOk =
				!this.filtreStatut || this.statutCorrespondFiltre(cmd.statutCommande, this.filtreStatut);
			const modeOk =
				!this.filtreModeReception ||
				(cmd.modeReception || '').toUpperCase() === this.filtreModeReception.toUpperCase();
			const pdvOk = !this.filtrePointVente || cmd.idPointVente === this.filtrePointVente;
			if (!statutOk || !modeOk || !pdvOk) return false;

			if (!terme) return true;
			return [cmd.numeroCommande, cmd.clientLibelle].filter(Boolean).join(' ').toLowerCase().includes(terme);
		});
	}

	private correspondMode(cmd: CommandeLigne): boolean {
		if (this.mode === 'toutes') return true;
		const codes = STATUTS_PAR_MODE[this.mode];
		const statut = (cmd.statutCommande || '').toUpperCase();
		return codes.some((code) => statut === code || this.normaliserStatut(statut) === this.normaliserStatut(code));
	}

	private statutCorrespondFiltre(statut?: string, filtre?: string | null): boolean {
		if (!filtre) return true;
		return this.normaliserStatut(statut) === this.normaliserStatut(filtre);
	}

	private commandesUniversMode(): CommandeLigne[] {
		if (this.mode === 'toutes') return this.commandes;
		return this.commandes.filter((c) => this.correspondMode(c));
	}

	private mettreAJourKpis(): void {
		const univers = this.commandesUniversMode();
		const total = univers.length;
		const ca = univers.reduce((acc, c) => acc + Number(c.montantTotal ?? 0), 0);
		const enAttente = this.commandes.filter((c) => this.normaliserStatut(c.statutCommande) === 'EN_ATTENTE').length;
		const livrees = this.commandes.filter((c) => this.normaliserStatut(c.statutCommande) === 'LIVREE').length;

		let cards: KpiCard[];
		switch (this.mode) {
			case 'attente':
				cards = [
					{label: 'En attente', value: String(total), icon: 'pi pi-clock', tone: 'orange'},
					{label: 'Montant estimé', value: this.formatMoney(ca), icon: 'pi pi-wallet', tone: 'lime'},
					{label: 'Toutes · en attente', value: String(enAttente), icon: 'pi pi-inbox', tone: 'blue'},
					{label: 'Commandes livrées', value: String(livrees), icon: 'pi pi-check-circle', tone: 'teal'}
				];
				break;
			case 'confirmees':
			case 'preparation':
				cards = [
					{label: 'Dans ce périmètre', value: String(total), icon: 'pi pi-shopping-cart', tone: 'lime'},
					{label: 'Montant total', value: this.formatMoney(ca), icon: 'pi pi-wallet', tone: 'blue'},
					{label: 'En attente (global)', value: String(enAttente), icon: 'pi pi-clock', tone: 'orange'},
					{label: 'Livrées (global)', value: String(livrees), icon: 'pi pi-check', tone: 'teal'}
				];
				break;
			case 'livrees':
			case 'annulees':
				cards = [
					{label: 'Commandes affichées', value: String(total), icon: 'pi pi-list', tone: 'teal'},
					{label: 'Montant cumulé', value: this.formatMoney(ca), icon: 'pi pi-wallet', tone: 'lime'},
					{label: 'En attente', value: String(enAttente), icon: 'pi pi-clock', tone: 'orange'},
					{label: 'Livrées', value: String(livrees), icon: 'pi pi-check-circle', tone: 'blue'}
				];
				break;
			default:
				cards = [
					{label: 'Commandes', value: String(total), icon: 'pi pi-shopping-bag', tone: 'lime'},
					{label: "Chiffre d'affaires", value: this.formatMoney(ca), icon: 'pi pi-chart-line', tone: 'blue'},
					{label: 'En attente', value: String(enAttente), icon: 'pi pi-clock', tone: 'orange'},
					{label: 'Livrées', value: String(livrees), icon: 'pi pi-check-circle', tone: 'teal'}
				];
		}
		this.kpis = cards;
	}

	private normaliserStatut(statut?: string): string {
		if (!statut) return '';
		const s = statut.trim().toUpperCase();
		if (s === 'CONFIRME') return 'CONFIRMEE';
		if (s === 'LIVRE') return 'LIVREE';
		if (s === 'ANNULE') return 'ANNULEE';
		return s;
	}

	private historiqueTime(h: HistoriqueStatutCommande): number {
		if (!h.dateChangement) return 0;
		const t = new Date(h.dateChangement).getTime();
		return Number.isNaN(t) ? 0 : t;
	}

	private nouveauFormulaire(): Commande {
		return {
			numeroCommande: '',
			modeReception: 'LIVRAISON',
			statutCommande: 'EN_ATTENTE',
			sousTotal: 0,
			montantReduction: 0,
			fraisLivraison: 0,
			montantTotal: 0,
			commentaire: ''
		};
	}

	private nouvelleLigneBrouillon(): LigneBrouillon {
		return {_key: `new-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`, quantite: 1, prixUnitaire: 0, montantLigne: 0};
	}
}