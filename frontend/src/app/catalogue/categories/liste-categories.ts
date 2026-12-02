import {CommonModule} from '@angular/common';
import {Component, OnInit} from '@angular/core';
import {FormsModule} from '@angular/forms';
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
import {ToggleSwitchModule} from 'primeng/toggleswitch';
import {CategorieProduit, CategoriesProduitService} from '../../../services/categories-produit.service';
import {FichiersService} from '../../../services/fichiers.service';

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

@Component({
	selector: 'app-liste-categories',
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
		ToggleSwitchModule,
		ToastModule,
		ConfirmDialogModule
	],
	providers: [MessageService, ConfirmationService],
	templateUrl: './liste-categories.html',
	styleUrl: './liste-categories.scss'
})
export class ListeCategories implements OnInit {
	loading = true;
	saving = false;
	uploadingImage = false;
	categories: CategorieProduit[] = [];
	categoriesFiltrees: CategorieProduit[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	filtreActif: string | null = null;
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: CategorieProduit = this.nouveauFormulaire();
	categorieActive = true;
	recapVisible = false;
	recap: CategorieProduit | null = null;
	imageLocale: File | null = null;
	imageApercu = '';
	nomFichierImage = '';
	imageSurvolee = false;
	readonly limiteurTexte = 500;

	readonly actifFilterOptions: OptionItem[] = [
		{label: 'Tous les statuts', value: null},
		{label: 'Actif', value: 'true'},
		{label: 'Inactif', value: 'false'}
	];

	constructor(
		private readonly categoriesService: CategoriesProduitService,
		private readonly fichiersService: FichiersService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		this.charger();
	}

	charger(): void {
		this.loading = true;
		this.categoriesService.lister().subscribe({
			next: (categories) => {
				this.categories = categories;
				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.categories = [];
				this.categoriesFiltrees = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les catégories.'
				});
			}
		});
	}

	onFiltreChange(): void {
		this.appliquerFiltres();
	}

	reinitialiserFiltres(): void {
		this.recherche = '';
		this.filtreActif = null;
		this.appliquerFiltres();
	}

	ouvrirCreation(): void {
		this.dialogMode = 'create';
		this.reinitialiserFormulaire();
		this.dialogVisible = true;
	}

	ouvrirDetail(categorie: CategorieProduit): void {
		this.dialogMode = 'detail';
		this.form = {...categorie, description: categorie.description || ''};
		this.categorieActive = categorie.estActive !== false;
		this.imageLocale = null;
		this.nomFichierImage = '';
		this.imageApercu = this.fichiersService.urlPublique(categorie.image);
		this.dialogVisible = true;
	}

	ouvrirRecap(categorie: CategorieProduit): void {
		this.recap = categorie;
		this.recapVisible = true;
	}

	fermerRecap(): void {
		this.recapVisible = false;
		this.recap = null;
	}

	modifierDepuisRecap(): void {
		if (!this.recap) return;
		const categorie = this.recap;
		this.fermerRecap();
		this.ouvrirDetail(categorie);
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
		this.form = this.nouveauFormulaire();
		this.categorieActive = true;
		this.reinitialiserImage();
	}

	compteur(valeur?: string): string {
		return `${(valeur || '').length}/${this.limiteurTexte}`;
	}

	onImageSelection(event: Event): void {
		const input = event.target as HTMLInputElement;
		const fichier = input.files?.[0];
		input.value = '';
		if (fichier) this.appliquerFichierImage(fichier);
	}

	onImageDrop(event: DragEvent): void {
		event.preventDefault();
		this.imageSurvolee = false;
		const fichier = event.dataTransfer?.files?.[0];
		if (fichier) this.appliquerFichierImage(fichier);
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
		this.form.image = undefined;
	}

	enregistrer(): void {
		if (!this.form.nom?.trim()) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champ requis',
				detail: 'Le nom de la catégorie est obligatoire.'
			});
			return;
		}

		this.saving = true;
		if (this.imageLocale) {
			this.uploadingImage = true;
			this.fichiersService.uploadImage(this.imageLocale, 'categories').subscribe({
				next: (reponse) => {
					this.uploadingImage = false;
					this.form.image = reponse.url;
					this.imageLocale = null;
					this.persister();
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
		this.persister();
	}

	supprimer(categorie: CategorieProduit): void {
		if (!categorie.idCategorie) return;
		this.confirmationService.confirm({
			header: 'Supprimer la catégorie',
			message: `Supprimer définitivement ${categorie.nom || 'cette catégorie'} ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.categoriesService.supprimer(categorie.idCategorie!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimé',
							detail: 'La catégorie a été supprimée.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer la catégorie (produits liés).'
						});
					}
				});
			}
		});
	}

	get dialogTitre(): string {
		return this.dialogMode === 'create' ? 'Nouvelle catégorie' : 'Fiche catégorie';
	}

	get dialogSousTitre(): string {
		return this.dialogMode === 'create'
			? 'Renseignez les informations pour créer une catégorie'
			: 'Mettez à jour les informations de la catégorie';
	}

	formaterDate(valeur?: string): string {
		if (!valeur) return '-';
		const numerique = Number(valeur);
		const date =
			Number.isFinite(numerique) && !String(valeur).includes('-')
				? new Date(numerique < 1_000_000_000_000 ? numerique * 1000 : numerique)
				: new Date(valeur);
		if (Number.isNaN(date.getTime())) return String(valeur);
		return new Intl.DateTimeFormat('fr-FR', {dateStyle: 'short'}).format(date);
	}

	private persister(): void {
		const payload: CategorieProduit = {
			...this.form,
			nom: this.form.nom!.trim(),
			description: this.form.description?.trim()?.slice(0, this.limiteurTexte) || undefined,
			image: this.form.image?.trim() || undefined,
			estActive: this.categorieActive
		};

		const requete =
			this.dialogMode === 'create'
				? this.categoriesService.enregistrer(payload)
				: this.categoriesService.modifier(payload);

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
							? 'Catégorie créée avec succès.'
							: 'Catégorie mise à jour avec succès.'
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
							? 'Impossible de créer la catégorie.'
							: 'Impossible de mettre à jour la catégorie.'
				});
			}
		});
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
		if (this.imageApercu.startsWith('blob:')) URL.revokeObjectURL(this.imageApercu);
		this.imageApercu = URL.createObjectURL(fichier);
	}

	private reinitialiserImage(): void {
		if (this.imageApercu.startsWith('blob:')) URL.revokeObjectURL(this.imageApercu);
		this.imageLocale = null;
		this.imageApercu = '';
		this.nomFichierImage = '';
		this.uploadingImage = false;
		this.imageSurvolee = false;
	}

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.categoriesFiltrees = this.categories.filter((categorie) => {
			const actifOk =
				!this.filtreActif ||
				(this.filtreActif === 'true' && categorie.estActive !== false) ||
				(this.filtreActif === 'false' && categorie.estActive === false);
			if (!actifOk) return false;
			if (!terme) return true;
			const haystack = [categorie.nom, categorie.description].filter(Boolean).join(' ').toLowerCase();
			return haystack.includes(terme);
		});
	}

	private mettreAJourKpis(): void {
		const total = this.categories.length;
		const actives = this.categories.filter((c) => c.estActive !== false).length;
		const inactives = total - actives;
		const avecImage = this.categories.filter((c) => !!c.image?.trim()).length;
		this.kpis = [
			{label: 'Total catégories', value: this.formatNumber(total), icon: 'pi pi-folder', tone: 'lime'},
			{label: 'Actives', value: this.formatNumber(actives), icon: 'pi pi-check-circle', tone: 'lime'},
			{label: 'Inactives', value: this.formatNumber(inactives), icon: 'pi pi-times-circle', tone: 'orange'},
			{label: 'Avec image', value: this.formatNumber(avecImage), icon: 'pi pi-image', tone: 'teal'}
		];
	}

	private nouveauFormulaire(): CategorieProduit {
		return {nom: '', description: '', image: '', estActive: true};
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}
}
