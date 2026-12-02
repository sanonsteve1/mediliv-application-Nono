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
import {InputTextModule} from 'primeng/inputtext';
import {SelectModule} from 'primeng/select';
import {TableModule} from 'primeng/table';
import {TextareaModule} from 'primeng/textarea';
import {ToastModule} from 'primeng/toast';
import {
	EtablissementSante,
	EtablissementsService,
	TypeEtablissement
} from '../../../services/etablissements.service';

type EtablissementMode = 'cliniques' | 'hopitaux' | 'centres-medicaux';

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

interface EtablissementLigne extends EtablissementSante {
	typeNom?: string;
}

@Component({
	selector: 'app-liste-etablissements',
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
	templateUrl: './liste-etablissements.html',
	styleUrl: './liste-etablissements.scss'
})
export class ListeEtablissements implements OnInit {
	mode: EtablissementMode = 'cliniques';
	loading = true;
	saving = false;
	etablissements: EtablissementLigne[] = [];
	etablissementsFiltres: EtablissementLigne[] = [];
	types: TypeEtablissement[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	filtreStatut: string | null = null;
	filtreVille: string | null = null;
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: EtablissementSante = this.nouveauFormulaire();
	villeOptions: OptionItem[] = [{label: 'Toutes les villes', value: null}];
	typeFormOptions: OptionItem[] = [];
	recapVisible = false;
	recap: EtablissementLigne | null = null;

	readonly statutOptions: OptionItem[] = [
		{label: 'Tous les statuts', value: null},
		{label: 'À vérifier', value: 'A_VERIFIER'},
		{label: 'Validé', value: 'VALIDE'},
		{label: 'Refusé', value: 'REFUSE'}
	];

	readonly statutFormOptions: OptionItem[] = this.statutOptions.slice(1);

	constructor(
		private readonly route: ActivatedRoute,
		private readonly etablissementsService: EtablissementsService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		this.route.data.subscribe((data) => {
			const mode = (data['mode'] as EtablissementMode) || 'cliniques';
			const changed = mode !== this.mode;
			this.mode = mode;
			if (changed) {
				this.filtreStatut = null;
				this.filtreVille = null;
				this.recherche = '';
			}
			if (changed || this.etablissements.length === 0) {
				this.charger();
			} else {
				this.mettreAJourTypesForm();
				this.appliquerFiltres();
				this.mettreAJourKpis();
			}
		});
	}

	get titrePage(): string {
		switch (this.mode) {
			case 'hopitaux':
				return 'Hôpitaux';
			case 'centres-medicaux':
				return 'Centres médicaux';
			default:
				return 'Cliniques';
		}
	}

	get sousTitrePage(): string {
		switch (this.mode) {
			case 'hopitaux':
				return 'Établissements hospitaliers partenaires.';
			case 'centres-medicaux':
				return 'Centres de santé et laboratoires.';
			default:
				return 'Cliniques privées enregistrées sur Mediliv.';
		}
	}

	get dialogTitre(): string {
		if (this.dialogMode === 'create') {
			return this.libelleCreation;
		}
		switch (this.mode) {
			case 'hopitaux':
				return 'Fiche hôpital';
			case 'centres-medicaux':
				return 'Fiche centre médical';
			default:
				return 'Fiche clinique';
		}
	}

	get libelleCreation(): string {
		switch (this.mode) {
			case 'hopitaux':
				return 'Nouvel hôpital';
			case 'centres-medicaux':
				return 'Nouveau centre';
			default:
				return 'Nouvelle clinique';
		}
	}

	charger(): void {
		this.loading = true;
		forkJoin({
			etablissements: this.etablissementsService.lister(),
			types: this.etablissementsService.listerTypes()
		}).subscribe({
			next: ({etablissements, types}) => {
				this.types = types;
				const typeMap = new Map(types.map((t) => [t.idType || '', t.nom || '']));
				this.etablissements = etablissements.map((e) => ({
					...e,
					typeNom: typeMap.get(e.idType || '') || '-'
				}));
				this.mettreAJourTypesForm();
				this.mettreAJourVilles();
				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.etablissements = [];
				this.etablissementsFiltres = [];
				this.villeOptions = [{label: 'Toutes les villes', value: null}];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les établissements.'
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
		this.filtreStatut = null;
		this.filtreVille = null;
		this.appliquerFiltres();
	}

	ouvrirCreation(): void {
		this.dialogMode = 'create';
		this.form = this.nouveauFormulaire();
		const typeDefaut = this.typeFormOptions.find((o) => o.value != null);
		if (typeDefaut?.value) {
			this.form.idType = typeDefaut.value;
		}
		this.dialogVisible = true;
	}

	ouvrirDetail(item: EtablissementLigne): void {
		this.dialogMode = 'detail';
		this.form = {
			...item,
			horaires: this.formaterHorairesAffichage(item.horaires),
			services: this.formaterServicesAffichage(item.services)
		};
		this.dialogVisible = true;
	}

	ouvrirRecap(item: EtablissementLigne): void {
		this.recap = item;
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
		if (!this.form.nom?.trim() || !this.form.ville?.trim() || !this.form.idType) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champs requis',
				detail: 'Le type, le nom et la ville sont obligatoires.'
			});
			return;
		}

		const payload: EtablissementSante = {
			idEtablissement: this.form.idEtablissement,
			idType: this.form.idType,
			nom: this.form.nom.trim(),
			telephone: this.form.telephone?.trim() || undefined,
			courriel: this.form.courriel?.trim() || undefined,
			adresse: this.form.adresse?.trim() || undefined,
			ville: this.form.ville.trim(),
			commune: this.form.commune?.trim() || undefined,
			horaires: this.normaliserHoraires(this.form.horaires),
			services: this.normaliserServices(this.form.services),
			statutValidation: this.normaliserStatut(this.form.statutValidation) || 'A_VERIFIER',
			dateVerification:
				this.normaliserStatut(this.form.statutValidation) === 'VALIDE'
					? new Date().toISOString()
					: this.form.dateVerification,
			// Ne pas renvoyer la géographie PostGIS (lecture seule côté UI).
			coordonnees: undefined
		};

		this.saving = true;
		const requete =
			this.dialogMode === 'create'
				? this.etablissementsService.enregistrer(payload)
				: this.etablissementsService.modifier(payload);

		requete.subscribe({
			next: () => {
				this.saving = false;
				this.dialogVisible = false;
				this.messageService.add({
					severity: 'success',
					summary: 'Succès',
					detail:
						this.dialogMode === 'create'
							? 'Établissement créé avec succès.'
							: 'Établissement mis à jour avec succès.'
				});
				this.charger();
			},
			error: (err) => {
				this.saving = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail:
						err?.error?.message ||
						err?.error?.detail ||
						(this.dialogMode === 'create'
							? 'Impossible de créer l’établissement.'
							: 'Impossible de mettre à jour l’établissement.')
				});
			}
		});
	}

	supprimer(item: EtablissementLigne): void {
		if (!item.idEtablissement) return;
		this.confirmationService.confirm({
			header: 'Supprimer l’établissement',
			message: `Supprimer définitivement ${item.nom || 'cet établissement'} ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.etablissementsService.supprimer(item.idEtablissement!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimé',
							detail: 'L’établissement a été supprimé.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer l’établissement.'
						});
					}
				});
			}
		});
	}

	libelleStatut(statut?: string): string {
		switch (this.normaliserStatut(statut)) {
			case 'VALIDE':
				return 'Validé';
			case 'REFUSE':
				return 'Refusé';
			case 'A_VERIFIER':
			case 'EN_ATTENTE':
				return 'À vérifier';
			default:
				return statut || 'Inconnu';
		}
	}

	classeStatut(statut?: string): string {
		switch (this.normaliserStatut(statut)) {
			case 'VALIDE':
				return 'ok';
			case 'REFUSE':
				return 'ko';
			case 'A_VERIFIER':
			case 'EN_ATTENTE':
				return 'warn';
			default:
				return 'muted';
		}
	}

	formaterHorairesAffichage(horaires?: string): string {
		if (!horaires?.trim()) return '';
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

	formaterServicesAffichage(services?: string): string {
		if (!services?.trim()) return '';
		try {
			const json = JSON.parse(services);
			if (Array.isArray(json)) return json.map(String).join(', ');
			if (json && typeof json === 'object') {
				return Object.values(json).map(String).join(', ');
			}
		} catch {
			return services;
		}
		return services;
	}

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.etablissementsFiltres = this.etablissements.filter((e) => {
			if (!this.correspondMode(e.typeNom)) return false;
			const statut = this.normaliserStatut(e.statutValidation);
			if (this.filtreStatut && statut !== this.normaliserStatut(this.filtreStatut)) return false;
			if (this.filtreVille && (e.ville || '') !== this.filtreVille) return false;
			if (!terme) return true;
			const haystack = [
				e.nom,
				e.typeNom,
				e.telephone,
				e.courriel,
				e.ville,
				e.commune,
				e.adresse,
				e.services,
				e.statutValidation
			]
				.filter(Boolean)
				.join(' ')
				.toLowerCase();
			return haystack.includes(terme);
		});
	}

	private mettreAJourVilles(): void {
		const base = this.etablissements.filter((e) => this.correspondMode(e.typeNom));
		const villes = [
			...new Set(base.map((e) => (e.ville || '').trim()).filter((v) => v.length > 0))
		].sort((a, b) => a.localeCompare(b, 'fr'));
		this.villeOptions = [
			{label: 'Toutes les villes', value: null},
			...villes.map((ville) => ({label: ville, value: ville}))
		];
	}

	private mettreAJourTypesForm(): void {
		this.typeFormOptions = this.types
			.filter((t) => this.correspondMode(t.nom))
			.map((t) => ({label: t.nom || 'Type', value: t.idType || null}))
			.filter((o) => !!o.value)
			.sort((a, b) => a.label.localeCompare(b.label, 'fr'));
	}

	private mettreAJourKpis(): void {
		const base = this.etablissements.filter((e) => this.correspondMode(e.typeNom));
		const total = base.length;
		const valides = base.filter((e) => this.normaliserStatut(e.statutValidation) === 'VALIDE').length;
		const aVerifier = base.filter((e) =>
			['A_VERIFIER', 'EN_ATTENTE'].includes(this.normaliserStatut(e.statutValidation))
		).length;
		const villes = new Set(
			base.map((e) => (e.ville || '').trim()).filter((v) => v.length > 0)
		).size;

		this.kpis = [
			{
				label: 'Dans cette vue',
				value: this.formatNumber(total),
				icon: 'pi pi-building',
				tone: 'lime'
			},
			{
				label: 'Validés',
				value: this.formatNumber(valides),
				icon: 'pi pi-check-circle',
				tone: 'teal'
			},
			{
				label: 'À vérifier',
				value: this.formatNumber(aVerifier),
				icon: 'pi pi-clock',
				tone: 'orange'
			},
			{
				label: 'Villes',
				value: this.formatNumber(villes),
				icon: 'pi pi-globe',
				tone: 'blue'
			}
		];
	}

	private nouveauFormulaire(): EtablissementSante {
		return {
			idType: undefined,
			nom: '',
			telephone: '',
			courriel: '',
			adresse: '',
			ville: '',
			commune: '',
			horaires: '',
			services: '',
			statutValidation: 'A_VERIFIER'
		};
	}

	private correspondMode(typeNom?: string): boolean {
		const n = this.normaliserTexte(typeNom);
		switch (this.mode) {
			case 'cliniques':
				return n.includes('clinique');
			case 'hopitaux':
				return n.includes('hopital');
			case 'centres-medicaux':
				return n.includes('centre') || n.includes('laboratoire');
			default:
				return true;
		}
	}

	private normaliserStatut(statut?: string): string {
		const s = (statut || '').toUpperCase();
		if (s === 'VALIDEE') return 'VALIDE';
		if (s === 'REFUSEE') return 'REFUSE';
		return s;
	}

	private normaliserTexte(valeur?: string): string {
		return (valeur || '')
			.normalize('NFD')
			.replace(/[\u0300-\u036f]/g, '')
			.toLowerCase()
			.trim();
	}

	private normaliserHoraires(horaires?: string): string | undefined {
		const brut = horaires?.trim();
		if (!brut) return undefined;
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
				if (cle && valeur) objet[cle] = valeur;
			}
			if (Object.keys(objet).length > 0) return JSON.stringify(objet);
			return JSON.stringify({horaire: brut});
		}
	}

	private normaliserServices(services?: string): string | undefined {
		const brut = services?.trim();
		if (!brut) return undefined;
		try {
			JSON.parse(brut);
			return brut;
		} catch {
			const items = brut
				.split(/[,;\n]/)
				.map((s) => s.trim())
				.filter(Boolean);
			return JSON.stringify(items);
		}
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}
}
