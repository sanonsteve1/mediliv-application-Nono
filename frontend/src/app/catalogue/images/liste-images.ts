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
import {ToastModule} from 'primeng/toast';
import {ToggleSwitchModule} from 'primeng/toggleswitch';
import {FichiersService} from '../../../services/fichiers.service';
import {ImageProduit, ImagesProduitService} from '../../../services/images-produit.service';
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

interface ImageLigne extends ImageProduit {
	produitLibelle?: string;
}

@Component({
	selector: 'app-liste-images',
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
		ToggleSwitchModule,
		ToastModule,
		ConfirmDialogModule
	],
	providers: [MessageService, ConfirmationService],
	templateUrl: './liste-images.html',
	styleUrl: './liste-images.scss'
})
export class ListeImages implements OnInit {
	loading = true;
	saving = false;
	uploadingImage = false;
	images: ImageLigne[] = [];
	imagesFiltrees: ImageLigne[] = [];
	produits: Produit[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	filtreProduit: string | null = null;
	filtrePrincipale: string | null = null;
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: ImageProduit = this.nouveauFormulaire();
	estPrincipale = false;
	recapVisible = false;
	recap: ImageLigne | null = null;
	imageLocale: File | null = null;
	imageApercu = '';
	nomFichierImage = '';
	imageSurvolee = false;
	produitFilterOptions: OptionItem[] = [{label: 'Tous les produits', value: null}];
	produitFormOptions: OptionItem[] = [];

	readonly principaleFilterOptions: OptionItem[] = [
		{label: 'Toutes', value: null},
		{label: 'Principale', value: 'true'},
		{label: 'Secondaire', value: 'false'}
	];

	constructor(
		private readonly imagesService: ImagesProduitService,
		private readonly produitsService: ProduitsService,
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
			images: this.imagesService.lister(),
			produits: this.produitsService.lister()
		}).subscribe({
			next: ({images, produits}) => {
				this.produits = produits;
				const produitMap = new Map(produits.map((p) => [p.idProduit!, p.nom || '-']));
				this.images = images.map((image) => ({
					...image,
					produitLibelle: image.idProduit ? produitMap.get(image.idProduit) || '-' : '-'
				}));
				this.produitFilterOptions = [
					{label: 'Tous les produits', value: null},
					...produits
						.filter((p) => !!p.idProduit)
						.map((p) => ({label: p.nom || '-', value: p.idProduit!}))
				];
				this.produitFormOptions = this.produitFilterOptions.slice(1);
				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.images = [];
				this.imagesFiltrees = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les images.'
				});
			}
		});
	}

	onFiltreChange(): void {
		this.appliquerFiltres();
	}

	reinitialiserFiltres(): void {
		this.recherche = '';
		this.filtreProduit = null;
		this.filtrePrincipale = null;
		this.appliquerFiltres();
	}

	ouvrirCreation(): void {
		this.dialogMode = 'create';
		this.reinitialiserFormulaire();
		this.dialogVisible = true;
	}

	ouvrirDetail(image: ImageLigne): void {
		this.dialogMode = 'detail';
		this.form = {...image};
		this.estPrincipale = !!image.estPrincipale;
		this.imageLocale = null;
		this.nomFichierImage = '';
		this.imageApercu = this.fichiersService.urlPublique(image.urlImage);
		this.dialogVisible = true;
	}

	ouvrirRecap(image: ImageLigne): void {
		this.recap = image;
		this.recapVisible = true;
	}

	fermerRecap(): void {
		this.recapVisible = false;
		this.recap = null;
	}

	modifierDepuisRecap(): void {
		if (!this.recap) return;
		const image = this.recap;
		this.fermerRecap();
		this.ouvrirDetail(image);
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
		this.estPrincipale = false;
		this.reinitialiserImage();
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
		this.form.urlImage = undefined;
	}

	enregistrer(): void {
		if (!this.form.idProduit) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Produit requis',
				detail: 'Choisissez un produit.'
			});
			return;
		}
		if (!this.imageLocale && !this.form.urlImage?.trim()) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Image requise',
				detail: 'Sélectionnez une image à associer.'
			});
			return;
		}

		this.saving = true;
		if (this.imageLocale) {
			this.uploadingImage = true;
			this.fichiersService.uploadImage(this.imageLocale, 'produits').subscribe({
				next: (reponse) => {
					this.uploadingImage = false;
					this.form.urlImage = reponse.url;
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

	supprimer(image: ImageLigne): void {
		if (!image.idImage) return;
		this.confirmationService.confirm({
			header: 'Supprimer l’image',
			message: `Supprimer l’image de ${image.produitLibelle || 'ce produit'} ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.imagesService.supprimer(image.idImage!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimé',
							detail: 'L’image a été supprimée.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer l’image.'
						});
					}
				});
			}
		});
	}

	get dialogTitre(): string {
		return this.dialogMode === 'create' ? 'Nouvelle image' : 'Fiche image';
	}

	get dialogSousTitre(): string {
		return this.dialogMode === 'create'
			? 'Associez une image à un produit du catalogue'
			: 'Mettez à jour l’image du produit';
	}

	private persister(): void {
		const payload: ImageProduit = {
			...this.form,
			urlImage: this.form.urlImage!.trim(),
			ordreAffichage: this.form.ordreAffichage ?? 0,
			estPrincipale: this.estPrincipale
		};

		const requete =
			this.dialogMode === 'create'
				? this.imagesService.enregistrer(payload)
				: this.imagesService.modifier(payload);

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
							? 'Image ajoutée avec succès.'
							: 'Image mise à jour avec succès.'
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
							? 'Impossible d’ajouter l’image.'
							: 'Impossible de mettre à jour l’image.'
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
		this.imagesFiltrees = this.images.filter((image) => {
			const produitOk = !this.filtreProduit || image.idProduit === this.filtreProduit;
			const principaleOk =
				!this.filtrePrincipale ||
				(this.filtrePrincipale === 'true' && !!image.estPrincipale) ||
				(this.filtrePrincipale === 'false' && !image.estPrincipale);
			if (!produitOk || !principaleOk) return false;
			if (!terme) return true;
			const haystack = [image.produitLibelle, image.urlImage].filter(Boolean).join(' ').toLowerCase();
			return haystack.includes(terme);
		});
	}

	private mettreAJourKpis(): void {
		const total = this.images.length;
		const principales = this.images.filter((i) => !!i.estPrincipale).length;
		const secondaires = total - principales;
		const produits = new Set(this.images.map((i) => i.idProduit).filter((id): id is string => !!id)).size;
		this.kpis = [
			{label: 'Total images', value: this.formatNumber(total), icon: 'pi pi-images', tone: 'lime'},
			{label: 'Principales', value: this.formatNumber(principales), icon: 'pi pi-star', tone: 'lime'},
			{label: 'Secondaires', value: this.formatNumber(secondaires), icon: 'pi pi-image', tone: 'blue'},
			{label: 'Produits liés', value: this.formatNumber(produits), icon: 'pi pi-box', tone: 'teal'}
		];
	}

	private nouveauFormulaire(): ImageProduit {
		return {urlImage: '', ordreAffichage: 0, estPrincipale: false};
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}
}
