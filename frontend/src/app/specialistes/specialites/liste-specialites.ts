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
import {Specialite, SpecialitesService} from '../../../services/specialites.service';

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
	selector: 'app-liste-specialites',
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
	templateUrl: './liste-specialites.html',
	styleUrl: './liste-specialites.scss'
})
export class ListeSpecialites implements OnInit {
	loading = true;
	saving = false;
	specialites: Specialite[] = [];
	specialitesFiltrees: Specialite[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	filtreActif: string | null = null;
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: Specialite = this.nouveauFormulaire();
	recapVisible = false;
	recap: Specialite | null = null;

	readonly actifOptions: OptionItem[] = [
		{label: 'Toutes', value: null},
		{label: 'Actives', value: 'true'},
		{label: 'Inactives', value: 'false'}
	];

	constructor(
		private readonly specialitesService: SpecialitesService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		this.charger();
	}

	get dialogTitre(): string {
		return this.dialogMode === 'create' ? 'Nouvelle spécialité' : 'Fiche spécialité';
	}

	charger(): void {
		this.loading = true;
		this.specialitesService.lister().subscribe({
			next: (specialites) => {
				this.specialites = specialites;
				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.specialites = [];
				this.specialitesFiltrees = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les spécialités.'
				});
			}
		});
	}

	onRechercheChange(): void {
		this.appliquerFiltres();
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
		this.form = this.nouveauFormulaire();
		this.dialogVisible = true;
	}

	ouvrirDetail(specialite: Specialite): void {
		this.dialogMode = 'detail';
		this.form = {...specialite};
		this.dialogVisible = true;
	}

	ouvrirRecap(specialite: Specialite): void {
		this.recap = specialite;
		this.recapVisible = true;
	}

	fermerRecap(): void {
		this.recapVisible = false;
		this.recap = null;
	}

	modifierDepuisRecap(): void {
		if (!this.recap) return;
		const item = this.recap;
		this.fermerRecap();
		this.ouvrirDetail(item);
	}

	enregistrer(): void {
		if (!this.form.nom?.trim()) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champs requis',
				detail: 'Le nom de la spécialité est obligatoire.'
			});
			return;
		}

		const payload: Specialite = {
			...this.form,
			nom: this.form.nom.trim(),
			description: this.form.description?.trim() || undefined,
			estActive: this.form.estActive !== false
		};

		this.saving = true;
		const requete =
			this.dialogMode === 'create'
				? this.specialitesService.enregistrer(payload)
				: this.specialitesService.modifier(payload);

		requete.subscribe({
			next: () => {
				this.saving = false;
				this.dialogVisible = false;
				this.messageService.add({
					severity: 'success',
					summary: 'Succès',
					detail:
						this.dialogMode === 'create'
							? 'Spécialité créée avec succès.'
							: 'Spécialité mise à jour avec succès.'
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
							? 'Impossible de créer la spécialité.'
							: 'Impossible de mettre à jour la spécialité.'
				});
			}
		});
	}

	supprimer(specialite: Specialite): void {
		if (!specialite.idSpecialite) return;
		this.confirmationService.confirm({
			header: 'Supprimer la spécialité',
			message: `Supprimer définitivement ${specialite.nom || 'cette spécialité'} ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.specialitesService.supprimer(specialite.idSpecialite!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimé',
							detail: 'La spécialité a été supprimée.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer (liens éventuels).'
						});
					}
				});
			}
		});
	}

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.specialitesFiltrees = this.specialites.filter((s) => {
			const actifOk = !this.filtreActif || String(s.estActive !== false) === this.filtreActif;
			if (!actifOk) return false;
			if (!terme) return true;
			const haystack = [s.nom, s.description].filter(Boolean).join(' ').toLowerCase();
			return haystack.includes(terme);
		});
	}

	private mettreAJourKpis(): void {
		const total = this.specialites.length;
		const actives = this.specialites.filter((s) => s.estActive !== false).length;
		const inactives = total - actives;

		this.kpis = [
			{
				label: 'Total spécialités',
				value: this.formatNumber(total),
				icon: 'pi pi-list',
				tone: 'lime'
			},
			{
				label: 'Actives',
				value: this.formatNumber(actives),
				icon: 'pi pi-check-circle',
				tone: 'teal'
			},
			{
				label: 'Inactives',
				value: this.formatNumber(inactives),
				icon: 'pi pi-times-circle',
				tone: 'orange'
			},
			{
				label: 'Catalogue',
				value: this.formatNumber(actives),
				icon: 'pi pi-heart',
				tone: 'blue'
			}
		];
	}

	private nouveauFormulaire(): Specialite {
		return {
			nom: '',
			description: '',
			estActive: true
		};
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}
}
