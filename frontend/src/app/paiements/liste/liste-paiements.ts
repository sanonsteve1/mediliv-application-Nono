import {CommonModule} from '@angular/common';
import {Component, OnInit} from '@angular/core';
import {FormsModule} from '@angular/forms';
import {ActivatedRoute} from '@angular/router';
import {forkJoin} from 'rxjs';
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
import {ToastModule} from 'primeng/toast';
import {Client, ClientsService} from '../../../services/clients.service';
import {annuaireClients, libelleClientCommande} from '../../shared/client-commande';
import {Commande, CommandesService} from '../../../services/commandes.service';
import {Paiement, PaiementsService} from '../../../services/paiements.service';
import {TentativePaiement, TentativePaiementService} from '../../../services/tentative-paiement.service';

type PaiementsMode = 'toutes' | 'attente' | 'echecs' | 'remboursements';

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

interface PaiementLigne extends Paiement {
	commandeLibelle?: string;
	clientLibelle?: string;
	statutNormalise?: string;
}

const STATUTS_PAR_MODE: Record<Exclude<PaiementsMode, 'toutes'>, string[]> = {
	attente: ['EN_ATTENTE', 'EN_COURS'],
	echecs: ['ECHEC', 'FAILED', 'CANCELLED'],
	remboursements: ['REMBOURSE', 'REMBOURSEE']
};

@Component({
	selector: 'app-liste-paiements',
	standalone: true,
	imports: [
		CommonModule,
		FormsModule,
		TableModule,
		ButtonModule,
		InputTextModule,
		InputNumberModule,
		IconFieldModule,
		InputIconModule,
		SelectModule,
		DialogModule,
		ToastModule,
		ConfirmDialogModule
	],
	providers: [MessageService, ConfirmationService],
	templateUrl: './liste-paiements.html',
	styleUrl: './liste-paiements.scss'
})
export class ListePaiements implements OnInit {
	mode: PaiementsMode = 'toutes';
	loading = true;
	saving = false;
	paiements: PaiementLigne[] = [];
	paiementsFiltres: PaiementLigne[] = [];
	tentatives: TentativePaiement[] = [];
	commandes: Commande[] = [];
	clients: Client[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	filtreStatut: string | null = null;
	filtreMode: string | null = null;
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: Paiement = this.nouveauFormulaire();
	recapVisible = false;
	recap: PaiementLigne | null = null;
	recapTentatives: TentativePaiement[] = [];

	statutFilterOptions: OptionItem[] = [
		{label: 'Tous les statuts', value: null},
		{label: 'En attente', value: 'EN_ATTENTE'},
		{label: 'En cours', value: 'EN_COURS'},
		{label: 'Payé', value: 'PAYE'},
		{label: 'Échec', value: 'ECHEC'},
		{label: 'Remboursé', value: 'REMBOURSE'}
	];

	readonly modeFilterOptions: OptionItem[] = [
		{label: 'Tous les modes', value: null},
		{label: 'YengaPay', value: 'YENGAPAY'},
		{label: 'Orange Money', value: 'ORANGE_MONEY'},
		{label: 'Moov Money', value: 'MOOV_MONEY'},
		{label: 'Paiement à la livraison', value: 'PAIEMENT_LIVRAISON'}
	];

	readonly modeFormOptions: OptionItem[] = this.modeFilterOptions.slice(1);
	readonly statutFormOptions: OptionItem[] = this.statutFilterOptions.slice(1);
	commandeFormOptions: OptionItem[] = [];

	constructor(
		private readonly route: ActivatedRoute,
		private readonly paiementsService: PaiementsService,
		private readonly tentativesService: TentativePaiementService,
		private readonly commandesService: CommandesService,
		private readonly clientsService: ClientsService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		this.route.data.subscribe((data) => {
			this.mode = (data['mode'] as PaiementsMode) || 'toutes';
			this.recherche = '';
			this.filtreStatut = null;
			this.filtreMode = null;
			this.charger();
		});
	}

	get titrePage(): string {
		switch (this.mode) {
			case 'attente':
				return 'Paiements en attente';
			case 'echecs':
				return 'Échecs de paiement';
			case 'remboursements':
				return 'Remboursements';
			default:
				return 'Transactions';
		}
	}

	get sousTitrePage(): string {
		switch (this.mode) {
			case 'attente':
				return 'Paiements en attente ou en cours de traitement.';
			case 'echecs':
				return 'Transactions en échec ou annulées.';
			case 'remboursements':
				return 'Paiements remboursés.';
			default:
				return 'Historique des transactions de paiement.';
		}
	}

	get peutCreer(): boolean {
		return this.mode === 'toutes' || this.mode === 'attente';
	}

	get editionBloquee(): boolean {
		return this.mode === 'remboursements';
	}

	get statutFiltreVisible(): boolean {
		return this.mode === 'toutes';
	}

	get dialogTitre(): string {
		return this.dialogMode === 'create' ? 'Nouveau paiement' : 'Modifier le paiement';
	}

	get dialogSousTitre(): string {
		return this.dialogMode === 'create'
			? 'Enregistrez une transaction liée à une commande.'
			: 'Mettez à jour les informations du paiement.';
	}

	charger(): void {
		this.loading = true;
		forkJoin({
			paiements: this.paiementsService.lister(),
			tentatives: this.tentativesService.lister(),
			commandes: this.commandesService.lister(),
			clients: this.clientsService.lister()
		}).subscribe({
			next: ({paiements, tentatives, commandes, clients}) => {
				this.tentatives = tentatives;
				this.commandes = commandes;
				this.clients = clients;

				const clientMap = annuaireClients(clients);
				const commandeMap = new Map(
					commandes.map((c) => {
						const client = libelleClientCommande(c, clientMap);
						return [c.idCommande || '', {numero: c.numeroCommande || 'Commande', client}];
					})
				);

				this.commandeFormOptions = commandes.map((c) => {
					const info = commandeMap.get(c.idCommande || '');
					return {
						label: `${info?.numero || 'CMD'} · ${info?.client || '-'}`,
						value: c.idCommande || null
					};
				});

				this.paiements = paiements
					.map((p) => {
						const info = commandeMap.get(p.idCommande || '');
						return {
							...p,
							commandeLibelle: info?.numero || '-',
							clientLibelle: info?.client || '-',
							statutNormalise: this.normaliserStatut(p.statut)
						};
					})
					.sort((a, b) => this.toTime(b.datePaiement || b.dateCreation) - this.toTime(a.datePaiement || a.dateCreation));

				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.paiements = [];
				this.paiementsFiltres = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les paiements.'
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
		this.filtreMode = null;
		this.appliquerFiltres();
	}

	ouvrirCreation(): void {
		this.dialogMode = 'create';
		this.form = this.nouveauFormulaire();
		this.dialogVisible = true;
	}

	ouvrirDetail(paiement: PaiementLigne): void {
		if (this.editionBloquee) return;
		this.dialogMode = 'detail';
		this.form = {...paiement};
		this.dialogVisible = true;
	}

	ouvrirRecap(paiement: PaiementLigne): void {
		this.recap = paiement;
		this.recapTentatives = this.tentatives
			.filter((t) => t.idPaiement === paiement.idPaiement)
			.sort((a, b) => this.toTime(b.dateTentative) - this.toTime(a.dateTentative));
		this.recapVisible = true;
	}

	fermerRecap(): void {
		this.recapVisible = false;
		this.recap = null;
		this.recapTentatives = [];
	}

	modifierDepuisRecap(): void {
		if (!this.recap || this.editionBloquee) return;
		const paiement = this.recap;
		this.fermerRecap();
		this.ouvrirDetail(paiement);
	}

	fermerDialog(): void {
		if (this.saving) return;
		this.dialogVisible = false;
	}

	onCommandeChange(): void {
		if (!this.form.idCommande || this.dialogMode !== 'create') return;
		const commande = this.commandes.find((c) => c.idCommande === this.form.idCommande);
		if (commande?.montantTotal != null) {
			this.form.montant = Number(commande.montantTotal);
		}
	}

	enregistrer(): void {
		if (!this.form.idCommande || !this.form.modePaiement || !this.form.statut) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champs requis',
				detail: 'Commande, mode de paiement et statut sont obligatoires.'
			});
			return;
		}
		if (this.form.montant == null || Number(this.form.montant) < 0) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Montant invalide',
				detail: 'Indiquez un montant valide.'
			});
			return;
		}

		const payload: Paiement = {
			...this.form,
			referencePaiement:
				this.form.referencePaiement?.trim() ||
				(this.dialogMode === 'create' ? `PAY-${Date.now()}` : this.form.referencePaiement),
			montant: Number(this.form.montant),
			referenceExterne: this.form.referenceExterne?.trim() || undefined,
			datePaiement: this.form.datePaiement || new Date().toISOString(),
			dateCreation: this.form.dateCreation || new Date().toISOString()
		};

		this.saving = true;
		const requete =
			this.dialogMode === 'create'
				? this.paiementsService.enregistrer(payload)
				: this.paiementsService.modifier(payload);

		requete.subscribe({
			next: () => {
				this.saving = false;
				this.dialogVisible = false;
				this.messageService.add({
					severity: 'success',
					summary: 'Succès',
					detail:
						this.dialogMode === 'create'
							? 'Paiement créé avec succès.'
							: 'Paiement mis à jour avec succès.'
				});
				this.charger();
			},
			error: () => {
				this.saving = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail:
						this.dialogMode === 'create'
							? 'Impossible de créer le paiement.'
							: 'Impossible de mettre à jour le paiement.'
				});
			}
		});
	}

	marquerPaye(paiement: PaiementLigne): void {
		this.changerStatut(paiement, 'PAYE');
	}

	marquerEchec(paiement: PaiementLigne): void {
		this.changerStatut(paiement, 'ECHEC');
	}

	marquerRembourse(paiement: PaiementLigne): void {
		this.changerStatut(paiement, 'REMBOURSE');
	}

	supprimer(paiement: PaiementLigne): void {
		if (!paiement.idPaiement) return;
		const statut = this.normaliserStatut(paiement.statut);
		if (statut === 'PAYE' || statut === 'REMBOURSE') return;

		this.confirmationService.confirm({
			header: 'Supprimer le paiement',
			message: `Supprimer le paiement ${paiement.referencePaiement || ''} ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.paiementsService.supprimer(paiement.idPaiement!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimé',
							detail: 'Le paiement a été supprimé.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer le paiement.'
						});
					}
				});
			}
		});
	}

	peutSupprimer(paiement: PaiementLigne): boolean {
		const statut = this.normaliserStatut(paiement.statut);
		return statut !== 'PAYE' && statut !== 'REMBOURSE';
	}

	peutMarquerPaye(paiement: PaiementLigne): boolean {
		const statut = this.normaliserStatut(paiement.statut);
		return statut === 'EN_ATTENTE' || statut === 'EN_COURS' || statut === 'ECHEC';
	}

	peutMarquerEchec(paiement: PaiementLigne): boolean {
		const statut = this.normaliserStatut(paiement.statut);
		return statut === 'EN_ATTENTE' || statut === 'EN_COURS';
	}

	peutMarquerRembourse(paiement: PaiementLigne): boolean {
		return this.normaliserStatut(paiement.statut) === 'PAYE';
	}

	formatMoney(value?: number): string {
		return new Intl.NumberFormat('fr-FR', {style: 'currency', currency: 'XOF'}).format(Number(value ?? 0));
	}

	formaterDate(valeur?: string): string {
		if (!valeur) return '-';
		const date = new Date(this.toTime(valeur));
		if (Number.isNaN(date.getTime())) return String(valeur);
		return new Intl.DateTimeFormat('fr-FR', {dateStyle: 'short', timeStyle: 'short'}).format(date);
	}

	libelleStatut(statut?: string): string {
		switch (this.normaliserStatut(statut)) {
			case 'EN_ATTENTE':
				return 'En attente';
			case 'EN_COURS':
				return 'En cours';
			case 'PAYE':
				return 'Payé';
			case 'ECHEC':
				return 'Échec';
			case 'REMBOURSE':
				return 'Remboursé';
			case 'CANCELLED':
				return 'Annulé';
			default:
				return statut || '-';
		}
	}

	classeStatut(statut?: string): string {
		switch (this.normaliserStatut(statut)) {
			case 'EN_ATTENTE':
			case 'EN_COURS':
				return 'warn';
			case 'PAYE':
				return 'ok';
			case 'ECHEC':
			case 'CANCELLED':
				return 'ko';
			case 'REMBOURSE':
				return 'muted';
			default:
				return 'muted';
		}
	}

	libelleMode(mode?: string): string {
		switch ((mode || '').toUpperCase()) {
			case 'YENGAPAY':
				return 'YengaPay';
			case 'ORANGE_MONEY':
				return 'Orange Money';
			case 'MOOV_MONEY':
				return 'Moov Money';
			case 'PAIEMENT_LIVRAISON':
				return 'À la livraison';
			default:
				return mode || '-';
		}
	}

	private changerStatut(paiement: PaiementLigne, statut: string): void {
		this.saving = true;
		this.paiementsService.modifier({...paiement, statut, datePaiement: paiement.datePaiement || new Date().toISOString()}).subscribe({
			next: () => {
				this.saving = false;
				this.fermerRecap();
				this.messageService.add({
					severity: 'success',
					summary: 'Statut mis à jour',
					detail: `Le paiement est maintenant « ${this.libelleStatut(statut)} ».`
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

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.paiementsFiltres = this.paiements.filter((p) => {
			if (!this.correspondMode(p)) return false;
			const statutOk =
				!this.filtreStatut || this.normaliserStatut(p.statut) === this.normaliserStatut(this.filtreStatut);
			const modeOk = !this.filtreMode || (p.modePaiement || '').toUpperCase() === this.filtreMode;
			if (!statutOk || !modeOk) return false;
			if (!terme) return true;
			return [p.referencePaiement, p.commandeLibelle, p.clientLibelle, p.referenceExterne]
				.filter(Boolean)
				.join(' ')
				.toLowerCase()
				.includes(terme);
		});
	}

	private correspondMode(p: PaiementLigne): boolean {
		if (this.mode === 'toutes') return true;
		const codes = STATUTS_PAR_MODE[this.mode];
		const statut = (p.statut || '').toUpperCase();
		return codes.some((code) => statut === code || this.normaliserStatut(statut) === this.normaliserStatut(code));
	}

	private mettreAJourKpis(): void {
		const univers = this.mode === 'toutes' ? this.paiements : this.paiements.filter((p) => this.correspondMode(p));
		const total = univers.length;
		const montant = univers.reduce((acc, p) => acc + Number(p.montant ?? 0), 0);
		const payes = this.paiements.filter((p) => this.normaliserStatut(p.statut) === 'PAYE');
		const montantPaye = payes.reduce((acc, p) => acc + Number(p.montant ?? 0), 0);
		const enAttente = this.paiements.filter((p) => {
			const s = this.normaliserStatut(p.statut);
			return s === 'EN_ATTENTE' || s === 'EN_COURS';
		}).length;
		const echecs = this.paiements.filter((p) => {
			const s = this.normaliserStatut(p.statut);
			return s === 'ECHEC' || s === 'CANCELLED';
		}).length;

		this.kpis = [
			{label: 'Transactions', value: this.formatNumber(total), icon: 'pi pi-credit-card', tone: 'lime'},
			{label: 'Montant affiché', value: this.formatMoney(montant), icon: 'pi pi-wallet', tone: 'blue'},
			{label: 'Encaissé (payé)', value: this.formatMoney(montantPaye), icon: 'pi pi-check-circle', tone: 'teal'},
			{
				label: this.mode === 'echecs' ? 'Échecs (global)' : 'En attente / cours',
				value: this.formatNumber(this.mode === 'echecs' ? echecs : enAttente),
				icon: this.mode === 'echecs' ? 'pi pi-ban' : 'pi pi-clock',
				tone: 'orange'
			}
		];
	}

	private normaliserStatut(statut?: string): string {
		if (!statut) return '';
		const s = statut.trim().toUpperCase();
		if (s === 'FAILED') return 'ECHEC';
		if (s === 'REMBOURSEE') return 'REMBOURSE';
		return s;
	}

	private nouveauFormulaire(): Paiement {
		return {
			modePaiement: 'PAIEMENT_LIVRAISON',
			statut: 'EN_ATTENTE',
			montant: 0,
			referencePaiement: '',
			referenceExterne: ''
		};
	}

	private toTime(valeur?: string): number {
		if (!valeur) return 0;
		const numerique = Number(valeur);
		if (Number.isFinite(numerique) && !String(valeur).includes('-')) {
			return numerique < 1_000_000_000_000 ? numerique * 1000 : numerique;
		}
		const t = new Date(valeur).getTime();
		return Number.isNaN(t) ? 0 : t;
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}
}
