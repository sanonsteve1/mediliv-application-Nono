import {CommonModule} from '@angular/common';
import {Component, OnInit} from '@angular/core';
import {FormsModule} from '@angular/forms';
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
import {TextareaModule} from 'primeng/textarea';
import {ToastModule} from 'primeng/toast';
import {ClientsService} from '../../../services/clients.service';
import {annuaireClients, libelleClientCommande} from '../../shared/client-commande';
import {Commande, CommandesService} from '../../../services/commandes.service';
import {Livraison, LivraisonsService} from '../../../services/livraisons.service';
import {SuiviLivraison, SuiviLivraisonsService} from '../../../services/suivi-livraisons.service';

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

interface LivraisonLigne extends Livraison {
	commandeLibelle?: string;
	clientLibelle?: string;
}

const TRANSITIONS: Record<string, string[]> = {
	EN_PREPARATION: ['PRISE_EN_CHARGE', 'ECHEC_ADRESSE'],
	PRISE_EN_CHARGE: ['EN_ROUTE', 'ECHEC_ABSENT', 'ECHEC_ADRESSE'],
	EN_ROUTE: ['ARRIVE', 'ECHEC_ABSENT', 'ECHEC_ADRESSE'],
	ARRIVE: ['LIVREE', 'ECHEC_ABSENT'],
	LIVREE: [],
	ECHEC_ABSENT: ['EN_PREPARATION'],
	ECHEC_ADRESSE: ['EN_PREPARATION']
};

@Component({
	selector: 'app-liste-livraisons',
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
	templateUrl: './liste-livraisons.html',
	styleUrl: './liste-livraisons.scss'
})
export class ListeLivraisons implements OnInit {
	loading = true;
	saving = false;
	livraisons: LivraisonLigne[] = [];
	livraisonsFiltrees: LivraisonLigne[] = [];
	suivis: SuiviLivraison[] = [];
	commandes: Commande[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	filtreStatut: string | null = null;
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: Livraison = this.nouveauFormulaire();
	recapVisible = false;
	recap: LivraisonLigne | null = null;
	recapSuivis: SuiviLivraison[] = [];
	commandeFormOptions: OptionItem[] = [];

	readonly statutFilterOptions: OptionItem[] = [
		{label: 'Tous les statuts', value: null},
		{label: 'En préparation', value: 'EN_PREPARATION'},
		{label: 'Prise en charge', value: 'PRISE_EN_CHARGE'},
		{label: 'En route', value: 'EN_ROUTE'},
		{label: 'Arrivé', value: 'ARRIVE'},
		{label: 'Livrée', value: 'LIVREE'},
		{label: 'Échec (absent)', value: 'ECHEC_ABSENT'},
		{label: 'Échec (adresse)', value: 'ECHEC_ADRESSE'}
	];

	readonly statutFormOptions: OptionItem[] = this.statutFilterOptions.slice(1);

	constructor(
		private readonly livraisonsService: LivraisonsService,
		private readonly suivisService: SuiviLivraisonsService,
		private readonly commandesService: CommandesService,
		private readonly clientsService: ClientsService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		this.charger();
	}

	charger(): void {
		this.loading = true;
		forkJoin({
			livraisons: this.livraisonsService.lister(),
			suivis: this.suivisService.lister(),
			commandes: this.commandesService.lister(),
			clients: this.clientsService.lister()
		}).subscribe({
			next: ({livraisons, suivis, commandes, clients}) => {
				this.suivis = suivis;
				this.commandes = commandes;
				const clientMap = annuaireClients(clients);
				const commandeMap = new Map(
					commandes.map((c) => {
						const client = libelleClientCommande(c, clientMap);
						return [c.idCommande || '', {numero: c.numeroCommande || 'Commande', client}];
					})
				);
				this.commandeFormOptions = commandes
					.filter((c) => (c.modeReception || '').toUpperCase() === 'LIVRAISON' || !c.modeReception)
					.map((c) => {
						const info = commandeMap.get(c.idCommande || '');
						return {label: `${info?.numero || 'CMD'} · ${info?.client || '-'}`, value: c.idCommande || null};
					});
				if (this.commandeFormOptions.length === 0) {
					this.commandeFormOptions = commandes.map((c) => {
						const info = commandeMap.get(c.idCommande || '');
						return {label: `${info?.numero || 'CMD'} · ${info?.client || '-'}`, value: c.idCommande || null};
					});
				}

				this.livraisons = livraisons
					.map((l) => {
						const info = commandeMap.get(l.idCommande || '');
						return {
							...l,
							commandeLibelle: info?.numero || '-',
							clientLibelle: info?.client || '-'
						};
					})
					.sort((a, b) => this.toTime(b.dateCreation) - this.toTime(a.dateCreation));

				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.livraisons = [];
				this.livraisonsFiltrees = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les livraisons.'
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
		this.appliquerFiltres();
	}

	ouvrirCreation(): void {
		this.dialogMode = 'create';
		this.form = this.nouveauFormulaire();
		this.dialogVisible = true;
	}

	ouvrirDetail(livraison: LivraisonLigne): void {
		this.dialogMode = 'detail';
		this.form = {...livraison};
		this.dialogVisible = true;
	}

	ouvrirRecap(livraison: LivraisonLigne): void {
		this.recap = livraison;
		this.recapSuivis = this.suivis
			.filter((s) => s.idLivraison === livraison.idLivraison)
			.sort((a, b) => this.toTime(b.dateSuivi) - this.toTime(a.dateSuivi));
		this.recapVisible = true;
	}

	fermerRecap(): void {
		this.recapVisible = false;
		this.recap = null;
		this.recapSuivis = [];
	}

	modifierDepuisRecap(): void {
		if (!this.recap) return;
		const l = this.recap;
		this.fermerRecap();
		this.ouvrirDetail(l);
	}

	fermerDialog(): void {
		if (this.saving) return;
		this.dialogVisible = false;
	}

	enregistrer(): void {
		if (!this.form.idCommande || !this.form.statutLivraison) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champs requis',
				detail: 'Commande et statut sont obligatoires.'
			});
			return;
		}

		const payload: Livraison = {
			...this.form,
			nomLivreur: this.form.nomLivreur?.trim() || undefined,
			telephoneLivreur: this.form.telephoneLivreur?.trim() || undefined,
			adresseLivraison: this.form.adresseLivraison?.trim() || undefined,
			coordonneesDestination: this.form.coordonneesDestination?.trim() || undefined,
			frais: Number(this.form.frais ?? 0),
			dateCreation: this.form.dateCreation || new Date().toISOString()
		};

		this.saving = true;
		const requete =
			this.dialogMode === 'create'
				? this.livraisonsService.enregistrer(payload)
				: this.livraisonsService.modifier(payload);

		requete.subscribe({
			next: () => {
				this.saving = false;
				this.dialogVisible = false;
				this.messageService.add({
					severity: 'success',
					summary: 'Succès',
					detail:
						this.dialogMode === 'create'
							? 'Livraison créée avec succès.'
							: 'Livraison mise à jour avec succès.'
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
							? 'Impossible de créer la livraison.'
							: 'Impossible de mettre à jour la livraison.'
				});
			}
		});
	}

	appliquerTransition(nouveauStatut: string, source: 'form' | 'recap' = 'form'): void {
		const base = source === 'recap' ? this.recap : ({...this.form} as LivraisonLigne);
		if (!base?.idLivraison) return;

		const payload: Livraison = {
			...base,
			statutLivraison: nouveauStatut,
			datePriseEnCharge:
				nouveauStatut === 'PRISE_EN_CHARGE'
					? new Date().toISOString()
					: base.datePriseEnCharge,
			dateLivraison: nouveauStatut === 'LIVREE' ? new Date().toISOString() : base.dateLivraison
		};

		this.saving = true;
		this.livraisonsService.modifier(payload).subscribe({
			next: () => {
				this.saving = false;
				if (source === 'recap') this.fermerRecap();
				else this.dialogVisible = false;
				this.messageService.add({
					severity: 'success',
					summary: 'Statut mis à jour',
					detail: `Livraison passée à « ${this.libelleStatut(nouveauStatut)} ».`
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

	supprimer(livraison: LivraisonLigne): void {
		if (!livraison.idLivraison) return;
		if (this.normaliser(livraison.statutLivraison) === 'LIVREE') return;

		this.confirmationService.confirm({
			header: 'Supprimer la livraison',
			message: `Supprimer la livraison de ${livraison.commandeLibelle || 'cette commande'} ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.livraisonsService.supprimer(livraison.idLivraison!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimée',
							detail: 'La livraison a été supprimée.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer la livraison.'
						});
					}
				});
			}
		});
	}

	peutSupprimer(livraison: LivraisonLigne): boolean {
		return this.normaliser(livraison.statutLivraison) !== 'LIVREE';
	}

	transitionsPour(livraison?: Livraison | null): string[] {
		if (!livraison) return [];
		return TRANSITIONS[this.normaliser(livraison.statutLivraison)] || [];
	}

	get transitionsContextuelles(): string[] {
		return this.transitionsPour(this.form);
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
		switch (this.normaliser(statut)) {
			case 'EN_PREPARATION':
				return 'En préparation';
			case 'PRISE_EN_CHARGE':
				return 'Prise en charge';
			case 'EN_ROUTE':
				return 'En route';
			case 'ARRIVE':
				return 'Arrivé';
			case 'LIVREE':
				return 'Livrée';
			case 'ECHEC_ABSENT':
				return 'Échec (absent)';
			case 'ECHEC_ADRESSE':
				return 'Échec (adresse)';
			default:
				return statut || '-';
		}
	}

	classeStatut(statut?: string): string {
		switch (this.normaliser(statut)) {
			case 'EN_PREPARATION':
			case 'PRISE_EN_CHARGE':
				return 'warn';
			case 'EN_ROUTE':
			case 'ARRIVE':
				return 'warn';
			case 'LIVREE':
				return 'ok';
			case 'ECHEC_ABSENT':
			case 'ECHEC_ADRESSE':
				return 'ko';
			default:
				return 'muted';
		}
	}

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.livraisonsFiltrees = this.livraisons.filter((l) => {
			const statutOk =
				!this.filtreStatut || this.normaliser(l.statutLivraison) === this.normaliser(this.filtreStatut);
			if (!statutOk) return false;
			if (!terme) return true;
			return [l.commandeLibelle, l.clientLibelle, l.nomLivreur, l.telephoneLivreur, l.adresseLivraison]
				.filter(Boolean)
				.join(' ')
				.toLowerCase()
				.includes(terme);
		});
	}

	private mettreAJourKpis(): void {
		const total = this.livraisons.length;
		const enCours = this.livraisons.filter((l) => {
			const s = this.normaliser(l.statutLivraison);
			return s === 'EN_ROUTE' || s === 'ARRIVE' || s === 'PRISE_EN_CHARGE';
		}).length;
		const livrees = this.livraisons.filter((l) => this.normaliser(l.statutLivraison) === 'LIVREE').length;
		const echecs = this.livraisons.filter((l) => this.normaliser(l.statutLivraison).startsWith('ECHEC')).length;
		this.kpis = [
			{label: 'Livraisons', value: this.formatNumber(total), icon: 'pi pi-truck', tone: 'lime'},
			{label: 'En cours', value: this.formatNumber(enCours), icon: 'pi pi-clock', tone: 'orange'},
			{label: 'Livrées', value: this.formatNumber(livrees), icon: 'pi pi-check-circle', tone: 'teal'},
			{label: 'Échecs', value: this.formatNumber(echecs), icon: 'pi pi-ban', tone: 'blue'}
		];
	}

	private nouveauFormulaire(): Livraison {
		return {
			statutLivraison: 'EN_PREPARATION',
			frais: 0,
			nomLivreur: '',
			telephoneLivreur: '',
			adresseLivraison: '',
			coordonneesDestination: ''
		};
	}

	private normaliser(statut?: string): string {
		return (statut || '').trim().toUpperCase();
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
