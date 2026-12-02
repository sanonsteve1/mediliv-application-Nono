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
import {AuthService} from '../../../services/auth.service';
import {MouvementStock, MouvementStockService} from '../../../services/mouvement-stock.service';
import {PointVente, PointVenteService} from '../../../services/point-vente.service';
import {Produit, ProduitsService} from '../../../services/produits.service';
import {StockProduit, StockProduitService} from '../../../services/stock-produit.service';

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

interface StockOption extends StockProduit {
	label: string;
	produitLibelle?: string;
	pointVenteLibelle?: string;
}

interface MouvementLigne extends MouvementStock {
	stockLibelle?: string;
	produitLibelle?: string;
	pointVenteLibelle?: string;
}

@Component({
	selector: 'app-liste-mouvements',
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
	templateUrl: './liste-mouvements.html',
	styleUrl: './liste-mouvements.scss'
})
export class ListeMouvements implements OnInit {
	loading = true;
	saving = false;
	mouvements: MouvementLigne[] = [];
	mouvementsFiltres: MouvementLigne[] = [];
	stocksOptions: StockOption[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	filtreType: string | null = null;
	filtreStock: string | null = null;
	dialogVisible = false;
	form: MouvementStock = this.nouveauFormulaire();
	recapVisible = false;
	recap: MouvementLigne | null = null;
	stockFilterOptions: OptionItem[] = [{label: 'Tous les stocks', value: null}];

	readonly typeFilterOptions: OptionItem[] = [
		{label: 'Tous les types', value: null},
		{label: 'Entrée', value: 'ENTREE'},
		{label: 'Sortie', value: 'SORTIE'},
		{label: 'Réservation', value: 'RESERVATION'},
		{label: 'Ajustement', value: 'AJUSTEMENT'}
	];

	readonly typeFormOptions: OptionItem[] = this.typeFilterOptions.slice(1);

	constructor(
		private readonly mouvementService: MouvementStockService,
		private readonly stockService: StockProduitService,
		private readonly produitsService: ProduitsService,
		private readonly pointVenteService: PointVenteService,
		private readonly authService: AuthService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		this.charger();
	}

	charger(): void {
		this.loading = true;
		forkJoin({
			mouvements: this.mouvementService.lister(),
			stocks: this.stockService.lister(),
			produits: this.produitsService.lister(),
			pointsVente: this.pointVenteService.lister()
		}).subscribe({
			next: ({mouvements, stocks, produits, pointsVente}) => {
				const produitMap = new Map(produits.map((p) => [p.idProduit!, p.nom || p.reference || 'Produit']));
				const pdvMap = new Map(pointsVente.map((p) => [p.idPointVente!, p.nom || 'Point de vente']));
				this.stocksOptions = stocks.map((stock) => {
					const produitLibelle = produitMap.get(stock.idProduit || '') || '-';
					const pointVenteLibelle = pdvMap.get(stock.idPointVente || '') || '-';
					return {
						...stock,
						produitLibelle,
						pointVenteLibelle,
						label: `${produitLibelle} · ${pointVenteLibelle}`
					};
				});
				this.stockFilterOptions = [
					{label: 'Tous les stocks', value: null},
					...this.stocksOptions.map((s) => ({label: s.label, value: s.idStock || null}))
				];
				const stockMap = new Map(this.stocksOptions.map((s) => [s.idStock!, s]));
				this.mouvements = mouvements
					.map((mouvement) => {
						const stock = stockMap.get(mouvement.idStock || '');
						return {
							...mouvement,
							stockLibelle: stock?.label || '-',
							produitLibelle: stock?.produitLibelle || '-',
							pointVenteLibelle: stock?.pointVenteLibelle || '-'
						};
					})
					.sort((a, b) => this.toTime(b.dateMouvement) - this.toTime(a.dateMouvement));
				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.mouvements = [];
				this.mouvementsFiltres = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les mouvements.'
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
		this.filtreType = null;
		this.filtreStock = null;
		this.appliquerFiltres();
	}

	ouvrirCreation(): void {
		this.form = this.nouveauFormulaire();
		this.dialogVisible = true;
	}

	fermerDialog(): void {
		if (this.saving) return;
		this.dialogVisible = false;
	}

	ouvrirRecap(mouvement: MouvementLigne): void {
		this.recap = mouvement;
		this.recapVisible = true;
	}

	fermerRecap(): void {
		this.recapVisible = false;
		this.recap = null;
	}

	enregistrer(): void {
		if (!this.form.idStock) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Stock requis',
				detail: 'Choisissez la ligne de stock concernée.'
			});
			return;
		}
		if (!this.form.typeMouvement) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Type requis',
				detail: 'Choisissez un type de mouvement.'
			});
			return;
		}
		if (this.form.quantite == null || Number(this.form.quantite) < 0) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Quantité invalide',
				detail: 'Indiquez une quantité valide.'
			});
			return;
		}

		const utilisateur = this.authService.getUtilisateurConnecte();
		const payload: MouvementStock = {
			idStock: this.form.idStock,
			typeMouvement: this.form.typeMouvement,
			quantite: Number(this.form.quantite),
			reference: this.form.reference?.trim() || undefined,
			motif: this.form.motif?.trim() || undefined,
			idUtilisateur: utilisateur?.id != null ? String(utilisateur.id) : undefined
		};

		this.saving = true;
		this.mouvementService.enregistrer(payload).subscribe({
			next: () => {
				this.saving = false;
				this.dialogVisible = false;
				this.messageService.add({
					severity: 'success',
					summary: 'Mouvement enregistré',
					detail: 'Le stock a été mis à jour selon le type de mouvement.'
				});
				this.charger();
			},
			error: (err) => {
				this.saving = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: err?.error?.message || 'Impossible d’enregistrer le mouvement.'
				});
			}
		});
	}

	supprimer(mouvement: MouvementLigne): void {
		if (!mouvement.idMouvement) return;
		this.confirmationService.confirm({
			header: 'Supprimer le mouvement',
			message:
				'La suppression n’annule pas l’effet déjà appliqué sur le stock. Continuer ?',
			icon: 'pi pi-exclamation-triangle',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.mouvementService.supprimer(mouvement.idMouvement!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimé',
							detail: 'Le mouvement a été supprimé.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer le mouvement.'
						});
					}
				});
			}
		});
	}

	libelleType(type?: string): string {
		switch ((type || '').toUpperCase()) {
			case 'ENTREE':
				return 'Entrée';
			case 'SORTIE':
				return 'Sortie';
			case 'RESERVATION':
				return 'Réservation';
			case 'AJUSTEMENT':
				return 'Ajustement';
			default:
				return type || '-';
		}
	}

	classeType(type?: string): string {
		switch ((type || '').toUpperCase()) {
			case 'ENTREE':
				return 'ok';
			case 'SORTIE':
				return 'ko';
			case 'RESERVATION':
				return 'warn';
			case 'AJUSTEMENT':
				return 'muted';
			default:
				return 'muted';
		}
	}

	formaterDate(valeur?: string): string {
		if (!valeur) return '-';
		const date = new Date(this.toTime(valeur));
		if (Number.isNaN(date.getTime())) return String(valeur);
		return new Intl.DateTimeFormat('fr-FR', {dateStyle: 'short', timeStyle: 'short'}).format(date);
	}

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.mouvementsFiltres = this.mouvements.filter((mouvement) => {
			const typeOk =
				!this.filtreType || (mouvement.typeMouvement || '').toUpperCase() === this.filtreType;
			const stockOk = !this.filtreStock || mouvement.idStock === this.filtreStock;
			if (!typeOk || !stockOk) return false;
			if (!terme) return true;
			return [mouvement.stockLibelle, mouvement.reference, mouvement.motif, mouvement.typeMouvement]
				.filter(Boolean)
				.join(' ')
				.toLowerCase()
				.includes(terme);
		});
	}

	private mettreAJourKpis(): void {
		const total = this.mouvements.length;
		const entrees = this.mouvements.filter((m) => (m.typeMouvement || '').toUpperCase() === 'ENTREE').length;
		const sorties = this.mouvements.filter((m) => (m.typeMouvement || '').toUpperCase() === 'SORTIE').length;
		const ajustements = this.mouvements.filter(
			(m) => (m.typeMouvement || '').toUpperCase() === 'AJUSTEMENT'
		).length;
		this.kpis = [
			{label: 'Total mouvements', value: this.formatNumber(total), icon: 'pi pi-arrows-h', tone: 'lime'},
			{label: 'Entrées', value: this.formatNumber(entrees), icon: 'pi pi-plus-circle', tone: 'teal'},
			{label: 'Sorties', value: this.formatNumber(sorties), icon: 'pi pi-minus-circle', tone: 'orange'},
			{label: 'Ajustements', value: this.formatNumber(ajustements), icon: 'pi pi-sliders-h', tone: 'blue'}
		];
	}

	private nouveauFormulaire(): MouvementStock {
		return {
			typeMouvement: 'ENTREE',
			quantite: 1,
			reference: '',
			motif: ''
		};
	}

	private toTime(valeur?: string): number {
		if (!valeur) return 0;
		const numerique = Number(valeur);
		if (Number.isFinite(numerique) && !String(valeur).includes('-')) {
			return numerique < 1_000_000_000_000 ? numerique * 1000 : numerique;
		}
		const time = new Date(valeur).getTime();
		return Number.isNaN(time) ? 0 : time;
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}
}
