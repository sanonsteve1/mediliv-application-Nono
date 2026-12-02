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
import {Pharmacie, PharmaciesService} from '../../../services/pharmacies.service';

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
	selector: 'app-liste-pharmacies',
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
	templateUrl: './liste-pharmacies.html',
	styleUrl: './liste-pharmacies.scss'
})
export class ListePharmacies implements OnInit {
	loading = true;
	saving = false;
	pharmacies: Pharmacie[] = [];
	pharmaciesFiltrees: Pharmacie[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	filtreStatut: string | null = null;
	filtreVille: string | null = null;
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: Pharmacie = this.nouveauFormulaire();
	villeOptions: OptionItem[] = [{label: 'Toutes les villes', value: null}];
	recapVisible = false;
	recap: Pharmacie | null = null;

	readonly statutOptions: OptionItem[] = [
		{label: 'Tous les statuts', value: null},
		{label: 'Actif', value: 'ACTIF'},
		{label: 'Inactif', value: 'INACTIF'},
		{label: 'En attente', value: 'EN_ATTENTE'},
		{label: 'Refusé', value: 'REFUSE'}
	];

	readonly statutFormOptions: OptionItem[] = this.statutOptions.slice(1);

	constructor(
		private readonly pharmaciesService: PharmaciesService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		this.charger();
	}

	charger(): void {
		this.loading = true;
		this.pharmaciesService.lister().subscribe({
			next: (pharmacies) => {
				this.pharmacies = pharmacies;
				this.mettreAJourVilles();
				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.pharmacies = [];
				this.pharmaciesFiltrees = [];
				this.villeOptions = [{label: 'Toutes les villes', value: null}];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger la liste des pharmacies.'
				});
			}
		});
	}

	onRechercheChange(): void {
		this.appliquerFiltres();
	}

	onStatutChange(): void {
		this.appliquerFiltres();
	}

	onVilleChange(): void {
		this.appliquerFiltres();
	}

	reinitialiserFiltres(): void {
		this.recherche = '';
		this.filtreStatut = null;
		this.filtreVille = null;
		this.appliquerFiltres();
	}

	ouvrirCreation(): void {
		this.dialogMode = 'create';
		this.form = this.nouveauFormulaire();
		this.dialogVisible = true;
	}

	ouvrirDetail(pharmacie: Pharmacie): void {
		this.dialogMode = 'detail';
		this.form = {
			...pharmacie,
			horaires: this.formaterHorairesAffichage(pharmacie.horaires)
		};
		this.dialogVisible = true;
	}

	ouvrirRecap(pharmacie: Pharmacie): void {
		this.recap = pharmacie;
		this.recapVisible = true;
	}

	fermerRecap(): void {
		this.recapVisible = false;
		this.recap = null;
	}

	modifierDepuisRecap(): void {
		if (!this.recap) return;
		const pharmacie = this.recap;
		this.fermerRecap();
		this.ouvrirDetail(pharmacie);
	}

	enregistrer(): void {
		if (!this.form.nomPharmacie?.trim() || !this.form.ville?.trim()) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champs requis',
				detail: 'Le nom et la ville sont obligatoires.'
			});
			return;
		}

		const horaires = this.normaliserHoraires(this.form.horaires);
		const payload: Pharmacie = {
			...this.form,
			nomPharmacie: this.form.nomPharmacie.trim(),
			numeroAgrement: this.form.numeroAgrement?.trim() || undefined,
			telephone: this.form.telephone?.trim() || undefined,
			courriel: this.form.courriel?.trim() || undefined,
			pays: this.form.pays?.trim() || 'Burkina Faso',
			ville: this.form.ville.trim(),
			commune: this.form.commune?.trim() || undefined,
			quartier: this.form.quartier?.trim() || undefined,
			adresse: this.form.adresse?.trim() || undefined,
			horaires,
			statut: this.form.statut || 'ACTIF',
			coordonnees: undefined
		};

		this.saving = true;
		const requete =
			this.dialogMode === 'create'
				? this.pharmaciesService.enregistrer(payload)
				: this.pharmaciesService.modifier(payload);

		requete.subscribe({
			next: () => {
				this.saving = false;
				this.dialogVisible = false;
				this.messageService.add({
					severity: 'success',
					summary: 'Succès',
					detail:
						this.dialogMode === 'create'
							? 'Pharmacie créée avec succès.'
							: 'Pharmacie mise à jour avec succès.'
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
							? 'Impossible de créer la pharmacie.'
							: 'Impossible de mettre à jour la pharmacie.'
				});
			}
		});
	}

	supprimer(pharmacie: Pharmacie): void {
		if (!pharmacie.idPharmacie) {
			return;
		}
		this.confirmationService.confirm({
			header: 'Supprimer la pharmacie',
			message: `Supprimer définitivement ${pharmacie.nomPharmacie || 'cette pharmacie'} ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.pharmaciesService.supprimer(pharmacie.idPharmacie!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimé',
							detail: 'La pharmacie a été supprimée.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer la pharmacie (liens éventuels).'
						});
					}
				});
			}
		});
	}

	get dialogTitre(): string {
		return this.dialogMode === 'create' ? 'Nouvelle pharmacie' : 'Fiche pharmacie';
	}

	libelleStatut(statut?: string): string {
		switch ((statut || '').toUpperCase()) {
			case 'ACTIF':
				return 'Actif';
			case 'INACTIF':
				return 'Inactif';
			case 'EN_ATTENTE':
				return 'En attente';
			case 'REFUSE':
				return 'Refusé';
			default:
				return statut || 'Inconnu';
		}
	}

	classeStatut(statut?: string): string {
		switch ((statut || '').toUpperCase()) {
			case 'ACTIF':
				return 'ok';
			case 'INACTIF':
			case 'REFUSE':
				return 'ko';
			case 'EN_ATTENTE':
				return 'warn';
			default:
				return 'muted';
		}
	}

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.pharmaciesFiltrees = this.pharmacies.filter((pharmacie) => {
			const statutOk =
				!this.filtreStatut || (pharmacie.statut || '').toUpperCase() === this.filtreStatut;
			const villeOk = !this.filtreVille || (pharmacie.ville || '') === this.filtreVille;
			if (!statutOk || !villeOk) {
				return false;
			}
			if (!terme) {
				return true;
			}
			const haystack = [
				pharmacie.nomPharmacie,
				pharmacie.numeroAgrement,
				pharmacie.telephone,
				pharmacie.courriel,
				pharmacie.ville,
				pharmacie.commune,
				pharmacie.quartier,
				pharmacie.adresse,
				pharmacie.statut
			]
				.filter(Boolean)
				.join(' ')
				.toLowerCase();
			return haystack.includes(terme);
		});
	}

	private mettreAJourVilles(): void {
		const villes = [
			...new Set(
				this.pharmacies
					.map((p) => (p.ville || '').trim())
					.filter((ville) => ville.length > 0)
			)
		].sort((a, b) => a.localeCompare(b, 'fr'));
		this.villeOptions = [
			{label: 'Toutes les villes', value: null},
			...villes.map((ville) => ({label: ville, value: ville}))
		];
	}

	private mettreAJourKpis(): void {
		const total = this.pharmacies.length;
		const actives = this.pharmacies.filter((p) => (p.statut || '').toUpperCase() === 'ACTIF').length;
		const inactives = this.pharmacies.filter((p) => (p.statut || '').toUpperCase() === 'INACTIF').length;
		const villes = new Set(
			this.pharmacies.map((p) => (p.ville || '').trim()).filter((ville) => ville.length > 0)
		).size;

		this.kpis = [
			{
				label: 'Total pharmacies',
				value: this.formatNumber(total),
				icon: 'pi pi-building',
				tone: 'lime'
			},
			{
				label: 'Actives',
				value: this.formatNumber(actives),
				icon: 'pi pi-check-circle',
				tone: 'lime'
			},
			{
				label: 'Inactives',
				value: this.formatNumber(inactives),
				icon: 'pi pi-times-circle',
				tone: 'orange'
			},
			{
				label: 'Villes distinctes',
				value: this.formatNumber(villes),
				icon: 'pi pi-globe',
				tone: 'teal'
			}
		];
	}

	private nouveauFormulaire(): Pharmacie {
		return {
			nomPharmacie: '',
			numeroAgrement: '',
			telephone: '',
			courriel: '',
			pays: 'Burkina Faso',
			ville: '',
			commune: '',
			quartier: '',
			adresse: '',
			horaires: '',
			statut: 'ACTIF'
		};
	}

	formaterHorairesAffichage(horaires?: string): string {
		if (!horaires?.trim()) {
			return '';
		}
		try {
			const json = JSON.parse(horaires);
			if (json && typeof json === 'object' && !Array.isArray(json)) {
				return Object.entries(json)
					.map(([jour, plage]) => `${jour}: ${plage}`)
					.join('\n');
			}
		} catch {
			return horaires;
		}
		return horaires;
	}

	private normaliserHoraires(horaires?: string): string | undefined {
		const brut = horaires?.trim();
		if (!brut) {
			return undefined;
		}
		try {
			JSON.parse(brut);
			return brut;
		} catch {
			const lignes = brut
				.split(/\r?\n/)
				.map((ligne) => ligne.trim())
				.filter(Boolean);
			const objet: Record<string, string> = {};
			for (const ligne of lignes) {
				const sep = ligne.indexOf(':');
				if (sep <= 0) continue;
				const cle = ligne.slice(0, sep).trim().toLowerCase();
				const valeur = ligne.slice(sep + 1).trim();
				if (cle && valeur) {
					objet[cle] = valeur;
				}
			}
			if (Object.keys(objet).length > 0) {
				return JSON.stringify(objet);
			}
			return JSON.stringify({horaire: brut});
		}
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}
}
