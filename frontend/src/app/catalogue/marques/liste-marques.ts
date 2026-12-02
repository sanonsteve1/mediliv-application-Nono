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
import {TableModule} from 'primeng/table';
import {TextareaModule} from 'primeng/textarea';
import {ToastModule} from 'primeng/toast';
import {FichiersService} from '../../../services/fichiers.service';
import {Marque, MarquesService} from '../../../services/marques.service';

interface KpiCard {
	label: string;
	value: string;
	icon: string;
	tone: 'blue' | 'lime' | 'orange' | 'teal';
}

@Component({
	selector: 'app-liste-marques',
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
		DialogModule,
		ToastModule,
		ConfirmDialogModule
	],
	providers: [MessageService, ConfirmationService],
	templateUrl: './liste-marques.html',
	styleUrl: './liste-marques.scss'
})
export class ListeMarques implements OnInit {
	loading = true;
	saving = false;
	uploadingImage = false;
	marques: Marque[] = [];
	marquesFiltrees: Marque[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: Marque = this.nouveauFormulaire();
	recapVisible = false;
	recap: Marque | null = null;
	imageLocale: File | null = null;
	imageApercu = '';
	nomFichierImage = '';
	imageSurvolee = false;
	readonly limiteurTexte = 500;

	constructor(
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
		this.marquesService.lister().subscribe({
			next: (marques) => {
				this.marques = marques;
				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.marques = [];
				this.marquesFiltrees = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les marques.'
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
		this.reinitialiserFormulaire();
		this.dialogVisible = true;
	}

	ouvrirDetail(marque: Marque): void {
		this.dialogMode = 'detail';
		this.form = {...marque, description: marque.description || ''};
		this.imageLocale = null;
		this.nomFichierImage = '';
		this.imageApercu = this.fichiersService.urlPublique(marque.logo);
		this.dialogVisible = true;
	}

	ouvrirRecap(marque: Marque): void {
		this.recap = marque;
		this.recapVisible = true;
	}

	fermerRecap(): void {
		this.recapVisible = false;
		this.recap = null;
	}

	modifierDepuisRecap(): void {
		if (!this.recap) return;
		const marque = this.recap;
		this.fermerRecap();
		this.ouvrirDetail(marque);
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
		this.form.logo = undefined;
	}

	enregistrer(): void {
		if (!this.form.nom?.trim()) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champ requis',
				detail: 'Le nom de la marque est obligatoire.'
			});
			return;
		}

		this.saving = true;
		if (this.imageLocale) {
			this.uploadingImage = true;
			this.fichiersService.uploadImage(this.imageLocale, 'marques').subscribe({
				next: (reponse) => {
					this.uploadingImage = false;
					this.form.logo = reponse.url;
					this.imageLocale = null;
					this.persister();
				},
				error: () => {
					this.saving = false;
					this.uploadingImage = false;
					this.messageService.add({
						severity: 'error',
						summary: 'Erreur',
						detail: 'Impossible d’envoyer le logo.'
					});
				}
			});
			return;
		}
		this.persister();
	}

	supprimer(marque: Marque): void {
		if (!marque.idMarque) return;
		this.confirmationService.confirm({
			header: 'Supprimer la marque',
			message: `Supprimer définitivement ${marque.nom || 'cette marque'} ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.marquesService.supprimer(marque.idMarque!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimé',
							detail: 'La marque a été supprimée.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer la marque (produits liés).'
						});
					}
				});
			}
		});
	}

	get dialogTitre(): string {
		return this.dialogMode === 'create' ? 'Nouvelle marque' : 'Fiche marque';
	}

	get dialogSousTitre(): string {
		return this.dialogMode === 'create'
			? 'Renseignez les informations pour créer une marque'
			: 'Mettez à jour les informations de la marque';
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
		const payload: Marque = {
			...this.form,
			nom: this.form.nom!.trim(),
			description: this.form.description?.trim()?.slice(0, this.limiteurTexte) || undefined,
			logo: this.form.logo?.trim() || undefined
		};

		const requete =
			this.dialogMode === 'create'
				? this.marquesService.enregistrer(payload)
				: this.marquesService.modifier(payload);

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
							? 'Marque créée avec succès.'
							: 'Marque mise à jour avec succès.'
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
							? 'Impossible de créer la marque.'
							: 'Impossible de mettre à jour la marque.'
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
		this.marquesFiltrees = !terme
			? [...this.marques]
			: this.marques.filter((marque) =>
					[marque.nom, marque.description]
						.filter(Boolean)
						.join(' ')
						.toLowerCase()
						.includes(terme)
				);
	}

	private mettreAJourKpis(): void {
		const total = this.marques.length;
		const avecDesc = this.marques.filter((m) => !!m.description?.trim()).length;
		const avecLogo = this.marques.filter((m) => !!m.logo?.trim()).length;
		const sansLogo = total - avecLogo;
		this.kpis = [
			{label: 'Total marques', value: this.formatNumber(total), icon: 'pi pi-tags', tone: 'lime'},
			{label: 'Avec description', value: this.formatNumber(avecDesc), icon: 'pi pi-align-left', tone: 'blue'},
			{label: 'Avec logo', value: this.formatNumber(avecLogo), icon: 'pi pi-image', tone: 'teal'},
			{label: 'Sans logo', value: this.formatNumber(sansLogo), icon: 'pi pi-minus-circle', tone: 'orange'}
		];
	}

	private nouveauFormulaire(): Marque {
		return {nom: '', description: '', logo: ''};
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}
}
