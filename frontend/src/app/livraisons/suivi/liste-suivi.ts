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
import {InputTextModule} from 'primeng/inputtext';
import {SelectModule} from 'primeng/select';
import {TableModule} from 'primeng/table';
import {TextareaModule} from 'primeng/textarea';
import {ToastModule} from 'primeng/toast';
import {CommandesService} from '../../../services/commandes.service';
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

interface SuiviLigne extends SuiviLivraison {
	livraisonLibelle?: string;
	livreurLibelle?: string;
}

@Component({
	selector: 'app-liste-suivi',
	standalone: true,
	imports: [
		CommonModule,
		FormsModule,
		TableModule,
		ButtonModule,
		InputTextModule,
		TextareaModule,
		IconFieldModule,
		InputIconModule,
		SelectModule,
		DialogModule,
		ToastModule,
		ConfirmDialogModule
	],
	providers: [MessageService, ConfirmationService],
	templateUrl: './liste-suivi.html',
	styleUrl: './liste-suivi.scss'
})
export class ListeSuivi implements OnInit {
	loading = true;
	saving = false;
	suivis: SuiviLigne[] = [];
	suivisFiltres: SuiviLigne[] = [];
	livraisons: Livraison[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: SuiviLivraison = this.nouveauFormulaire();
	recapVisible = false;
	recap: SuiviLigne | null = null;
	livraisonFormOptions: OptionItem[] = [];

	readonly statutFormOptions: OptionItem[] = [
		{label: 'En préparation', value: 'EN_PREPARATION'},
		{label: 'Prise en charge', value: 'PRISE_EN_CHARGE'},
		{label: 'En route', value: 'EN_ROUTE'},
		{label: 'Arrivé', value: 'ARRIVE'},
		{label: 'Livrée', value: 'LIVREE'},
		{label: 'Échec (absent)', value: 'ECHEC_ABSENT'},
		{label: 'Échec (adresse)', value: 'ECHEC_ADRESSE'}
	];

	constructor(
		private readonly suivisService: SuiviLivraisonsService,
		private readonly livraisonsService: LivraisonsService,
		private readonly commandesService: CommandesService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		this.charger();
	}

	charger(): void {
		this.loading = true;
		forkJoin({
			suivis: this.suivisService.lister(),
			livraisons: this.livraisonsService.lister(),
			commandes: this.commandesService.lister()
		}).subscribe({
			next: ({suivis, livraisons, commandes}) => {
				this.livraisons = livraisons;
				const cmdMap = new Map(commandes.map((c) => [c.idCommande || '', c.numeroCommande || 'Commande']));
				this.livraisonFormOptions = livraisons.map((l) => ({
					label: `${cmdMap.get(l.idCommande || '') || 'CMD'} · ${l.nomLivreur || 'Sans livreur'}`,
					value: l.idLivraison || null
				}));

				this.suivis = suivis
					.map((s) => {
						const liv = livraisons.find((l) => l.idLivraison === s.idLivraison);
						return {
							...s,
							livraisonLibelle: liv
								? `${cmdMap.get(liv.idCommande || '') || 'CMD'}`
								: '-',
							livreurLibelle: liv?.nomLivreur || '-'
						};
					})
					.sort((a, b) => this.toTime(b.dateSuivi) - this.toTime(a.dateSuivi));

				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.suivis = [];
				this.suivisFiltres = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger le suivi.'
				});
			}
		});
	}

	onRechercheChange(): void {
		this.appliquerFiltres();
	}

	reinitialiserFiltres(): void {
		this.recherche = '';
		this.appliquerFiltres();
	}

	ouvrirCreation(): void {
		this.dialogMode = 'create';
		this.form = this.nouveauFormulaire();
		this.dialogVisible = true;
	}

	ouvrirDetail(suivi: SuiviLigne): void {
		this.dialogMode = 'detail';
		this.form = {...suivi};
		this.dialogVisible = true;
	}

	ouvrirRecap(suivi: SuiviLigne): void {
		this.recap = suivi;
		this.recapVisible = true;
	}

	fermerRecap(): void {
		this.recapVisible = false;
		this.recap = null;
	}

	modifierDepuisRecap(): void {
		if (!this.recap) return;
		const s = this.recap;
		this.fermerRecap();
		this.ouvrirDetail(s);
	}

	fermerDialog(): void {
		if (this.saving) return;
		this.dialogVisible = false;
	}

	enregistrer(): void {
		if (!this.form.idLivraison || !this.form.statut) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champs requis',
				detail: 'Livraison et statut sont obligatoires.'
			});
			return;
		}

		const payload: SuiviLivraison = {
			...this.form,
			commentaire: this.form.commentaire?.trim() || undefined,
			coordonnees: this.form.coordonnees?.trim() || undefined,
			dateSuivi: this.form.dateSuivi || new Date().toISOString()
		};

		this.saving = true;
		const requete =
			this.dialogMode === 'create'
				? this.suivisService.enregistrer(payload)
				: this.suivisService.modifier(payload);

		requete.subscribe({
			next: () => {
				this.saving = false;
				this.dialogVisible = false;
				this.messageService.add({
					severity: 'success',
					summary: 'Succès',
					detail: this.dialogMode === 'create' ? 'Point de suivi ajouté.' : 'Suivi mis à jour.'
				});
				this.charger();
			},
			error: () => {
				this.saving = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible d’enregistrer le suivi.'
				});
			}
		});
	}

	supprimer(suivi: SuiviLigne): void {
		if (!suivi.idSuivi) return;
		this.confirmationService.confirm({
			header: 'Supprimer le suivi',
			message: 'Supprimer ce point de suivi ?',
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.suivisService.supprimer(suivi.idSuivi!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimé',
							detail: 'Le point de suivi a été supprimé.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer le suivi.'
						});
					}
				});
			}
		});
	}

	formaterDate(valeur?: string): string {
		if (!valeur) return '-';
		const date = new Date(this.toTime(valeur));
		if (Number.isNaN(date.getTime())) return String(valeur);
		return new Intl.DateTimeFormat('fr-FR', {dateStyle: 'short', timeStyle: 'short'}).format(date);
	}

	libelleStatut(statut?: string): string {
		const opt = this.statutFormOptions.find((o) => o.value === (statut || '').toUpperCase());
		return opt?.label || statut || '-';
	}

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.suivisFiltres = !terme
			? [...this.suivis]
			: this.suivis.filter((s) =>
					[s.livraisonLibelle, s.livreurLibelle, s.statut, s.commentaire]
						.filter(Boolean)
						.join(' ')
						.toLowerCase()
						.includes(terme)
				);
	}

	private mettreAJourKpis(): void {
		const total = this.suivis.length;
		const auj = new Date();
		auj.setHours(0, 0, 0, 0);
		const aujMs = auj.getTime();
		const duJour = this.suivis.filter((s) => this.toTime(s.dateSuivi) >= aujMs).length;
		const livraisonsSuivies = new Set(this.suivis.map((s) => s.idLivraison).filter(Boolean)).size;
		this.kpis = [
			{label: 'Points de suivi', value: String(total), icon: 'pi pi-map-marker', tone: 'lime'},
			{label: 'Aujourd’hui', value: String(duJour), icon: 'pi pi-calendar', tone: 'orange'},
			{label: 'Livraisons suivies', value: String(livraisonsSuivies), icon: 'pi pi-truck', tone: 'blue'},
			{label: 'Livraisons totales', value: String(this.livraisons.length), icon: 'pi pi-list', tone: 'teal'}
		];
	}

	private nouveauFormulaire(): SuiviLivraison {
		return {statut: 'EN_ROUTE', commentaire: '', coordonnees: ''};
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
}
