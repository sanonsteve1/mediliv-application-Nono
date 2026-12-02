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
import {TabsModule} from 'primeng/tabs';
import {TextareaModule} from 'primeng/textarea';
import {ToastModule} from 'primeng/toast';
import {ToggleSwitchModule} from 'primeng/toggleswitch';
import {CategorieProduit, CategoriesProduitService} from '../../../services/categories-produit.service';
import {FichiersService} from '../../../services/fichiers.service';
import {Marque, MarquesService} from '../../../services/marques.service';
import {Produit, ProduitsService} from '../../../services/produits.service';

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

interface ProduitLigne extends Produit {
	categorieLibelle?: string;
	marqueLibelle?: string;
}

@Component({
	selector: 'app-liste-produits',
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
		TabsModule,
		ToggleSwitchModule,
		ToastModule,
		ConfirmDialogModule
	],
	providers: [MessageService, ConfirmationService],
	templateUrl: './liste-produits.html',
	styleUrl: './liste-produits.scss'
})
export class ListeProduits implements OnInit {
	loading = true;
	saving = false;
	produits: ProduitLigne[] = [];
	produitsFiltres: ProduitLigne[] = [];
	categories: CategorieProduit[] = [];
	marques: Marque[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	filtreCategorie: string | null = null;
	filtreMarque: string | null = null;
	filtreActif: string | null = null;
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: Produit = this.nouveauFormulaire();
	categorieFilterOptions: OptionItem[] = [{label: 'Toutes les catégories', value: null}];
	marqueFilterOptions: OptionItem[] = [{label: 'Toutes les marques', value: null}];
	categorieFormOptions: OptionItem[] = [];
	marqueFormOptions: OptionItem[] = [];
	recapVisible = false;
	recap: ProduitLigne | null = null;

	readonly actifFilterOptions: OptionItem[] = [
		{label: 'Tous les statuts', value: null},
		{label: 'Actif', value: 'true'},
		{label: 'Inactif', value: 'false'}
	];

	readonly uniteOptions: OptionItem[] = [
		{label: 'Boîte', value: 'boîte'},
		{label: 'Flacon', value: 'flacon'},
		{label: 'Pot', value: 'pot'},
		{label: 'Tube', value: 'tube'},
		{label: 'Paquet', value: 'paquet'},
		{label: 'Pièce', value: 'pièce'},
		{label: 'Pain', value: 'pain'},
		{label: 'Sachet', value: 'sachet'}
	];

	readonly limiteurTexte = 500;
	ongletProduit: string = 'general';
	produitActif = true;
	infosComplementairesOuvertes = false;
	imageSurvolee = false;
	imageLocale: File | null = null;
	imageApercu = '';
	nomFichierImage = '';
	uploadingImage = false;

	constructor(
		private readonly produitsService: ProduitsService,
		private readonly categoriesService: CategoriesProduitService,
		private readonly marquesService: MarquesService,
		private readonly fichiersService: FichiersService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		this.charger();
	}

	charger(): void {
		this.loading = true;
		forkJoin({
			produits: this.produitsService.lister(),
			categories: this.categoriesService.lister(),
			marques: this.marquesService.lister()
		}).subscribe({
			next: ({produits, categories, marques}) => {
				this.categories = categories;
				this.marques = marques;
				const catMap = new Map(categories.map((c) => [c.idCategorie!, c.nom || '-']));
				const marqueMap = new Map(marques.map((m) => [m.idMarque!, m.nom || '-']));
				this.produits = produits.map((p) => ({
					...p,
					categorieLibelle: p.idCategorie ? catMap.get(p.idCategorie) || '-' : '-',
					marqueLibelle: p.idMarque ? marqueMap.get(p.idMarque) || '-' : '-'
				}));
				this.categorieFilterOptions = [
					{label: 'Toutes les catégories', value: null},
					...categories
						.filter((c) => !!c.idCategorie)
						.map((c) => ({label: c.nom || '-', value: c.idCategorie!}))
				];
				this.marqueFilterOptions = [
					{label: 'Toutes les marques', value: null},
					...marques
						.filter((m) => !!m.idMarque)
						.map((m) => ({label: m.nom || '-', value: m.idMarque!}))
				];
				this.categorieFormOptions = this.categorieFilterOptions.slice(1);
				this.marqueFormOptions = this.marqueFilterOptions.slice(1);
				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.produits = [];
				this.produitsFiltres = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger le catalogue produits.'
				});
			}
		});
	}

	onFiltreChange(): void {
		this.appliquerFiltres();
	}

	reinitialiserFiltres(): void {
		this.recherche = '';
		this.filtreCategorie = null;
		this.filtreMarque = null;
		this.filtreActif = null;
		this.appliquerFiltres();
	}

	ouvrirCreation(): void {
		this.dialogMode = 'create';
		this.reinitialiserFormulaire();
		this.dialogVisible = true;
	}

	ouvrirDetail(produit: ProduitLigne): void {
		this.dialogMode = 'detail';
		this.ongletProduit = 'general';
		this.infosComplementairesOuvertes = false;
		this.form = {
			...produit,
			description: produit.description || '',
			composition: produit.composition || '',
			conseilsUtilisation: produit.conseilsUtilisation || ''
		};
		this.produitActif = produit.estActif !== false;
		this.imageLocale = null;
		this.nomFichierImage = '';
		this.imageApercu = this.fichiersService.urlPublique(produit.imagePrincipale);
		this.dialogVisible = true;
	}

	ouvrirRecap(produit: ProduitLigne): void {
		this.recap = produit;
		this.recapVisible = true;
	}

	fermerRecap(): void {
		this.recapVisible = false;
		this.recap = null;
	}

	modifierDepuisRecap(): void {
		if (!this.recap) return;
		const produit = this.recap;
		this.fermerRecap();
		this.ouvrirDetail(produit);
	}

	urlPublique(chemin?: string): string {
		return this.fichiersService.urlPublique(chemin);
	}

	fermerDialog(): void {
		if (this.saving || this.uploadingImage) return;
		this.dialogVisible = false;
		this.reinitialiserImage();
	}

	reinitialiserFormulaire(): void {
		this.ongletProduit = 'general';
		this.infosComplementairesOuvertes = false;
		this.produitActif = true;
		this.form = this.nouveauFormulaire();
		this.reinitialiserImage();
	}

	compteur(valeur?: string): string {
		return `${(valeur || '').length}/${this.limiteurTexte}`;
	}

	onImageSelection(event: Event): void {
		const input = event.target as HTMLInputElement;
		const fichier = input.files?.[0];
		input.value = '';
		if (fichier) {
			this.appliquerFichierImage(fichier);
		}
	}

	onImageDrop(event: DragEvent): void {
		event.preventDefault();
		this.imageSurvolee = false;
		const fichier = event.dataTransfer?.files?.[0];
		if (fichier) {
			this.appliquerFichierImage(fichier);
		}
	}

	onImageDragOver(event: DragEvent): void {
		event.preventDefault();
		this.imageSurvolee = true;
	}

	onImageDragLeave(): void {
		this.imageSurvolee = false;
	}

	retirerImage(): void {
		this.reinitialiserImage();
		this.form.imagePrincipale = undefined;
	}

	enregistrer(): void {
		if (!this.form.nom?.trim() || !this.form.reference?.trim() || !this.form.codeBarres?.trim()) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champs requis',
				detail: 'Référence, code-barres et nom sont obligatoires.'
			});
			this.ongletProduit = 'general';
			return;
		}
		if (!this.form.idCategorie) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Catégorie requise',
				detail: 'Choisissez une catégorie pour le produit.'
			});
			this.ongletProduit = 'general';
			return;
		}

		this.saving = true;
		if (this.imageLocale) {
			this.uploadingImage = true;
			this.fichiersService.uploadImage(this.imageLocale, 'produits').subscribe({
				next: (reponse) => {
					this.uploadingImage = false;
					this.form.imagePrincipale = reponse.url;
					this.imageLocale = null;
					this.persisterProduit();
				},
				error: () => {
					this.saving = false;
					this.uploadingImage = false;
					this.messageService.add({
						severity: 'error',
						summary: 'Erreur',
						detail: 'Impossible d’envoyer l’image.'
					});
				}
			});
			return;
		}

		this.persisterProduit();
	}

	private appliquerFichierImage(fichier: File): void {
		if (!fichier.type.startsWith('image/')) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Fichier invalide',
				detail: 'Sélectionnez une image JPG ou PNG.'
			});
			return;
		}
		if (fichier.size > 5 * 1024 * 1024) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Fichier trop volumineux',
				detail: 'La taille maximale est de 5 Mo.'
			});
			return;
		}

		this.imageLocale = fichier;
		this.nomFichierImage = fichier.name;
		if (this.imageApercu.startsWith('blob:')) {
			URL.revokeObjectURL(this.imageApercu);
		}
		this.imageApercu = URL.createObjectURL(fichier);
	}

	private persisterProduit(): void {
		const payload: Produit = {
			...this.form,
			nom: this.form.nom!.trim(),
			reference: this.form.reference!.trim(),
			codeBarres: this.form.codeBarres?.trim() || undefined,
			description: this.tronquer(this.form.description),
			composition: this.tronquer(this.form.composition),
			conseilsUtilisation: this.tronquer(this.form.conseilsUtilisation),
			unite: this.form.unite?.trim() || undefined,
			imagePrincipale: this.form.imagePrincipale?.trim() || undefined,
			prixVente: this.form.prixVente ?? 0,
			estActif: this.produitActif
		};

		const requete =
			this.dialogMode === 'create'
				? this.produitsService.enregistrer(payload)
				: this.produitsService.modifier(payload);

		requete.subscribe({
			next: () => {
				this.saving = false;
				this.dialogVisible = false;
				this.reinitialiserImage();
				this.messageService.add({
					severity: 'success',
					summary: 'Succès',
					detail:
						this.dialogMode === 'create'
							? 'Produit créé avec succès.'
							: 'Produit mis à jour avec succès.'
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
							? 'Impossible de créer le produit.'
							: 'Impossible de mettre à jour le produit.'
				});
			}
		});
	}

	private reinitialiserImage(): void {
		if (this.imageApercu.startsWith('blob:')) {
			URL.revokeObjectURL(this.imageApercu);
		}
		this.imageLocale = null;
		this.imageApercu = '';
		this.nomFichierImage = '';
		this.uploadingImage = false;
	}

	supprimer(produit: ProduitLigne): void {
		if (!produit.idProduit) return;
		this.confirmationService.confirm({
			header: 'Supprimer le produit',
			message: `Supprimer définitivement ${produit.nom || 'ce produit'} ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.produitsService.supprimer(produit.idProduit!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimé',
							detail: 'Le produit a été supprimé.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer le produit (liens éventuels).'
						});
					}
				});
			}
		});
	}

	get dialogTitre(): string {
		return this.dialogMode === 'create' ? 'Nouveau produit' : 'Fiche produit';
	}

	get dialogSousTitre(): string {
		return this.dialogMode === 'create'
			? 'Renseignez les informations pour enregistrer un nouveau produit'
			: 'Mettez à jour les informations du produit sélectionné';
	}

	formatPrix(prix?: number): string {
		if (prix == null || Number.isNaN(Number(prix))) return '-';
		return new Intl.NumberFormat('fr-FR').format(Number(prix)) + ' FCFA';
	}

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.produitsFiltres = this.produits.filter((produit) => {
			const catOk = !this.filtreCategorie || produit.idCategorie === this.filtreCategorie;
			const marqueOk = !this.filtreMarque || produit.idMarque === this.filtreMarque;
			const actifOk =
				!this.filtreActif ||
				String(produit.estActif !== false) === this.filtreActif ||
				(this.filtreActif === 'false' && produit.estActif === false);
			if (!catOk || !marqueOk || !actifOk) return false;
			if (!terme) return true;
			const haystack = [
				produit.nom,
				produit.reference,
				produit.codeBarres,
				produit.categorieLibelle,
				produit.marqueLibelle,
				produit.unite
			]
				.filter(Boolean)
				.join(' ')
				.toLowerCase();
			return haystack.includes(terme);
		});
	}

	private mettreAJourKpis(): void {
		const total = this.produits.length;
		const actifs = this.produits.filter((p) => p.estActif !== false).length;
		const inactifs = total - actifs;
		const categories = new Set(
			this.produits.map((p) => p.idCategorie).filter((id): id is string => !!id)
		).size;
		this.kpis = [
			{label: 'Total produits', value: this.formatNumber(total), icon: 'pi pi-box', tone: 'lime'},
			{label: 'Actifs', value: this.formatNumber(actifs), icon: 'pi pi-check-circle', tone: 'lime'},
			{label: 'Inactifs', value: this.formatNumber(inactifs), icon: 'pi pi-times-circle', tone: 'orange'},
			{label: 'Catégories', value: this.formatNumber(categories), icon: 'pi pi-folder', tone: 'teal'}
		];
	}

	private nouveauFormulaire(): Produit {
		return {
			reference: '',
			nom: '',
			codeBarres: '',
			description: '',
			composition: '',
			conseilsUtilisation: '',
			prixVente: 0,
			unite: 'boîte',
			imagePrincipale: '',
			estActif: true
		};
	}

	private tronquer(valeur?: string): string | undefined {
		const texte = valeur?.trim();
		if (!texte) return undefined;
		return texte.slice(0, this.limiteurTexte);
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}
}
