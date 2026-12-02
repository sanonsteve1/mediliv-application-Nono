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
import {TextareaModule} from 'primeng/textarea';
import {ToastModule} from 'primeng/toast';
import {AuthService} from '../../../services/auth.service';
import {MouvementStock, MouvementStockService} from '../../../services/mouvement-stock.service';
import {PointVente, PointVenteService} from '../../../services/point-vente.service';
import {Produit, ProduitsService} from '../../../services/produits.service';
import {StockProduit, StockProduitService} from '../../../services/stock-produit.service';

type StocksMode = 'etat' | 'alertes' | 'inventaires';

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

interface StockLigne extends StockProduit {
	produitLibelle?: string;
	pointVenteLibelle?: string;
	label?: string;
	enAlerte?: boolean;
}

@Component({
	selector: 'app-liste-stocks',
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
	templateUrl: './liste-stocks.html',
	styleUrl: './liste-stocks.scss'
})
export class ListeStocks implements OnInit {
	mode: StocksMode = 'etat';
	loading = true;
	saving = false;
	stocks: StockLigne[] = [];
	stocksFiltres: StockLigne[] = [];
	produits: Produit[] = [];
	pointsVente: PointVente[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	filtreProduit: string | null = null;
	filtrePointVente: string | null = null;
	filtreAlerte: string | null = null;
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: StockProduit = this.nouveauFormulaire();
	recapVisible = false;
	recap: StockLigne | null = null;
	inventaireVisible = false;
	inventaire: MouvementStock = this.nouveauInventaire();
	inventaireStock: StockLigne | null = null;
	produitFilterOptions: OptionItem[] = [{label: 'Tous les produits', value: null}];
	pointVenteFilterOptions: OptionItem[] = [{label: 'Tous les points de vente', value: null}];
	produitFormOptions: OptionItem[] = [];
	pointVenteFormOptions: OptionItem[] = [];

	readonly alerteFilterOptions: OptionItem[] = [
		{label: 'Tous les niveaux', value: null},
		{label: 'En alerte', value: 'true'},
		{label: 'Hors alerte', value: 'false'}
	];

	constructor(
		private readonly route: ActivatedRoute,
		private readonly stockService: StockProduitService,
		private readonly mouvementService: MouvementStockService,
		private readonly produitsService: ProduitsService,
		private readonly pointVenteService: PointVenteService,
		private readonly authService: AuthService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		const mode = this.route.snapshot.data['mode'] as StocksMode | undefined;
		this.mode = mode || 'etat';
		if (this.mode === 'alertes') {
			this.filtreAlerte = 'true';
		}
		this.charger();
	}

	get titrePage(): string {
		switch (this.mode) {
			case 'alertes':
				return 'Alertes de rupture';
			case 'inventaires':
				return 'Inventaires';
			default:
				return 'État des stocks';
		}
	}

	get sousTitrePage(): string {
		switch (this.mode) {
			case 'alertes':
				return 'Stocks dont la quantité disponible atteint ou dépasse le seuil d’alerte.';
			case 'inventaires':
				return 'Inventaire courant et saisies d’ajustement par produit / point de vente.';
			default:
				return 'Quantités disponibles, réservées et seuils d’alerte par point de vente.';
		}
	}

	get libelleCreation(): string {
		return this.mode === 'inventaires' ? 'Saisir un inventaire' : 'Nouveau stock';
	}

	get dialogTitre(): string {
		return this.dialogMode === 'create' ? 'Nouveau stock' : 'Fiche stock';
	}

	get dialogSousTitre(): string {
		return this.dialogMode === 'create'
			? 'Associez un produit à un point de vente et définissez les quantités.'
			: 'Mettez à jour les quantités et le seuil d’alerte.';
	}

	charger(): void {
		this.loading = true;
		forkJoin({
			stocks: this.stockService.lister(),
			produits: this.produitsService.lister(),
			pointsVente: this.pointVenteService.lister()
		}).subscribe({
			next: ({stocks, produits, pointsVente}) => {
				this.produits = produits;
				this.pointsVente = pointsVente;
				const produitMap = new Map(produits.map((p) => [p.idProduit!, p.nom || p.reference || 'Produit']));
				const pdvMap = new Map(pointsVente.map((p) => [p.idPointVente!, p.nom || 'Point de vente']));
				this.produitFilterOptions = [
					{label: 'Tous les produits', value: null},
					...produits.map((p) => ({label: p.nom || p.reference || 'Produit', value: p.idProduit || null}))
				];
				this.pointVenteFilterOptions = [
					{label: 'Tous les points de vente', value: null},
					...pointsVente.map((p) => ({label: p.nom || 'Point de vente', value: p.idPointVente || null}))
				];
				this.produitFormOptions = this.produitFilterOptions.slice(1);
				this.pointVenteFormOptions = this.pointVenteFilterOptions.slice(1);
				this.stocks = stocks.map((stock) => {
					const dispo = Number(stock.quantiteDisponible ?? 0);
					const seuil = Number(stock.seuilAlerte ?? 0);
					const produitLibelle = produitMap.get(stock.idProduit || '') || '-';
					const pointVenteLibelle = pdvMap.get(stock.idPointVente || '') || '-';
					return {
						...stock,
						produitLibelle,
						pointVenteLibelle,
						label: `${produitLibelle} · ${pointVenteLibelle}`,
						enAlerte: dispo <= seuil
					};
				});
				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.stocks = [];
				this.stocksFiltres = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les stocks.'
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
		this.filtreProduit = null;
		this.filtrePointVente = null;
		this.filtreAlerte = this.mode === 'alertes' ? 'true' : null;
		this.appliquerFiltres();
	}

	ouvrirCreation(): void {
		if (this.mode === 'inventaires') {
			this.ouvrirInventaire();
			return;
		}
		this.dialogMode = 'create';
		this.form = this.nouveauFormulaire();
		this.dialogVisible = true;
	}

	ouvrirDetail(stock: StockLigne): void {
		if (this.mode === 'inventaires') {
			this.ouvrirInventaire(stock);
			return;
		}
		this.dialogMode = 'detail';
		this.form = {...stock};
		this.dialogVisible = true;
	}

	ouvrirRecap(stock: StockLigne): void {
		this.recap = stock;
		this.recapVisible = true;
	}

	fermerRecap(): void {
		this.recapVisible = false;
		this.recap = null;
	}

	modifierDepuisRecap(): void {
		if (!this.recap) return;
		const stock = this.recap;
		this.fermerRecap();
		this.ouvrirDetail(stock);
	}

	fermerDialog(): void {
		if (this.saving) return;
		this.dialogVisible = false;
	}

	ouvrirInventaire(stock?: StockLigne): void {
		this.inventaireStock = stock || null;
		this.inventaire = {
			...this.nouveauInventaire(),
			idStock: stock?.idStock,
			quantite: stock?.quantiteDisponible ?? 0
		};
		this.inventaireVisible = true;
	}

	fermerInventaire(): void {
		if (this.saving) return;
		this.inventaireVisible = false;
		this.inventaireStock = null;
	}

	enregistrer(): void {
		if (!this.form.idProduit || !this.form.idPointVente) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champs requis',
				detail: 'Produit et point de vente sont obligatoires.'
			});
			return;
		}
		if (this.dialogMode === 'create') {
			const doublon = this.stocks.some(
				(s) => s.idProduit === this.form.idProduit && s.idPointVente === this.form.idPointVente
			);
			if (doublon) {
				this.messageService.add({
					severity: 'warn',
					summary: 'Doublon',
					detail: 'Un stock existe déjà pour ce produit et ce point de vente.'
				});
				return;
			}
		}

		const payload: StockProduit = {
			...this.form,
			quantiteDisponible: Number(this.form.quantiteDisponible ?? 0),
			quantiteReservee: Number(this.form.quantiteReservee ?? 0),
			seuilAlerte: Number(this.form.seuilAlerte ?? 0)
		};

		this.saving = true;
		const requete =
			this.dialogMode === 'create'
				? this.stockService.enregistrer(payload)
				: this.stockService.modifier(payload);

		requete.subscribe({
			next: () => {
				this.saving = false;
				this.dialogVisible = false;
				this.messageService.add({
					severity: 'success',
					summary: 'Succès',
					detail:
						this.dialogMode === 'create'
							? 'Stock créé avec succès.'
							: 'Stock mis à jour avec succès.'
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
							? 'Impossible de créer le stock.'
							: 'Impossible de mettre à jour le stock.'
				});
			}
		});
	}

	enregistrerInventaire(): void {
		if (!this.inventaire.idStock) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Stock requis',
				detail: 'Choisissez une ligne de stock à inventorier.'
			});
			return;
		}
		if (this.inventaire.quantite == null || Number(this.inventaire.quantite) < 0) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Quantité invalide',
				detail: 'Indiquez la quantité constatée.'
			});
			return;
		}

		const utilisateur = this.authService.getUtilisateurConnecte();
		const payload: MouvementStock = {
			idStock: this.inventaire.idStock,
			typeMouvement: 'AJUSTEMENT',
			quantite: Number(this.inventaire.quantite),
			reference: this.inventaire.reference?.trim() || undefined,
			motif: this.inventaire.motif?.trim() || 'Inventaire',
			idUtilisateur: utilisateur?.id != null ? String(utilisateur.id) : undefined
		};

		this.saving = true;
		this.mouvementService.enregistrer(payload).subscribe({
			next: () => {
				this.saving = false;
				this.inventaireVisible = false;
				this.messageService.add({
					severity: 'success',
					summary: 'Inventaire enregistré',
					detail: 'Le stock a été ajusté à la quantité constatée.'
				});
				this.charger();
			},
			error: () => {
				this.saving = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible d’enregistrer l’inventaire.'
				});
			}
		});
	}

	supprimer(stock: StockLigne): void {
		if (!stock.idStock) return;
		this.confirmationService.confirm({
			header: 'Supprimer le stock',
			message: `Supprimer le stock de ${stock.produitLibelle || 'ce produit'} (${stock.pointVenteLibelle || 'PDV'}) ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.stockService.supprimer(stock.idStock!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimé',
							detail: 'Le stock a été supprimé.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer le stock (mouvements liés éventuels).'
						});
					}
				});
			}
		});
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

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.stocksFiltres = this.stocks.filter((stock) => {
			const produitOk = !this.filtreProduit || stock.idProduit === this.filtreProduit;
			const pdvOk = !this.filtrePointVente || stock.idPointVente === this.filtrePointVente;
			const alerteOk =
				!this.filtreAlerte ||
				(this.filtreAlerte === 'true' && !!stock.enAlerte) ||
				(this.filtreAlerte === 'false' && !stock.enAlerte);
			if (!produitOk || !pdvOk || !alerteOk) return false;
			if (!terme) return true;
			return [stock.produitLibelle, stock.pointVenteLibelle]
				.filter(Boolean)
				.join(' ')
				.toLowerCase()
				.includes(terme);
		});
	}

	private mettreAJourKpis(): void {
		const total = this.stocks.length;
		const alertes = this.stocks.filter((s) => s.enAlerte).length;
		const reserves = this.stocks.reduce((acc, s) => acc + Number(s.quantiteReservee ?? 0), 0);
		const pdv = new Set(this.stocks.map((s) => s.idPointVente).filter(Boolean)).size;
		this.kpis = [
			{label: 'Lignes de stock', value: this.formatNumber(total), icon: 'pi pi-box', tone: 'lime'},
			{label: 'En alerte', value: this.formatNumber(alertes), icon: 'pi pi-exclamation-triangle', tone: 'orange'},
			{label: 'Qté réservée', value: this.formatNumber(reserves), icon: 'pi pi-lock', tone: 'blue'},
			{label: 'Points de vente', value: this.formatNumber(pdv), icon: 'pi pi-shop', tone: 'teal'}
		];
	}

	private nouveauFormulaire(): StockProduit {
		return {
			quantiteDisponible: 0,
			quantiteReservee: 0,
			seuilAlerte: 5
		};
	}

	private nouveauInventaire(): MouvementStock {
		return {
			typeMouvement: 'AJUSTEMENT',
			quantite: 0,
			reference: '',
			motif: 'Inventaire'
		};
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}
}
