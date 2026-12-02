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
import {
	DisponibiliteSpecialiste,
	DisponibilitesSpecialisteService
} from '../../../services/disponibilites-specialiste.service';
import {
	Specialiste,
	SpecialistesService,
	UtilisateurOption
} from '../../../services/specialistes.service';

interface KpiCard {
	label: string;
	value: string;
	icon: string;
	tone: 'blue' | 'lime' | 'orange' | 'teal';
}

interface OptionItem {
	label: string;
	value: string | number | null;
}

interface DisponibiliteLigne extends DisponibiliteSpecialiste {
	specialisteLibelle?: string;
	jourLibelle?: string;
}

const JOURS: {value: number; label: string}[] = [
	{value: 1, label: 'Lundi'},
	{value: 2, label: 'Mardi'},
	{value: 3, label: 'Mercredi'},
	{value: 4, label: 'Jeudi'},
	{value: 5, label: 'Vendredi'},
	{value: 6, label: 'Samedi'},
	{value: 7, label: 'Dimanche'}
];

@Component({
	selector: 'app-liste-disponibilites',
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
		ToastModule,
		ConfirmDialogModule
	],
	providers: [MessageService, ConfirmationService],
	templateUrl: './liste-disponibilites.html',
	styleUrl: './liste-disponibilites.scss'
})
export class ListeDisponibilites implements OnInit {
	loading = true;
	saving = false;
	disponibilites: DisponibiliteLigne[] = [];
	disponibilitesFiltrees: DisponibiliteLigne[] = [];
	specialistes: Specialiste[] = [];
	utilisateurs: UtilisateurOption[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	filtreSpecialiste: string | null = null;
	filtreJour: number | null = null;
	filtreActif: string | null = null;
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: DisponibiliteSpecialiste = this.nouveauFormulaire();
	specialisteOptions: OptionItem[] = [];
	recapVisible = false;
	recap: DisponibiliteLigne | null = null;

	readonly jourOptions: OptionItem[] = [
		{label: 'Tous les jours', value: null},
		...JOURS.map((j) => ({label: j.label, value: j.value}))
	];

	readonly jourFormOptions: OptionItem[] = JOURS.map((j) => ({
		label: j.label,
		value: j.value
	}));

	readonly actifOptions: OptionItem[] = [
		{label: 'Toutes', value: null},
		{label: 'Actives', value: 'true'},
		{label: 'Inactives', value: 'false'}
	];

	constructor(
		private readonly disponibilitesService: DisponibilitesSpecialisteService,
		private readonly specialistesService: SpecialistesService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		this.charger();
	}

	get dialogTitre(): string {
		return this.dialogMode === 'create' ? 'Nouvelle disponibilité' : 'Fiche disponibilité';
	}

	get specialisteFormOptions(): OptionItem[] {
		return this.specialisteOptions.filter((o) => o.value != null);
	}

	charger(): void {
		this.loading = true;
		forkJoin({
			dispos: this.disponibilitesService.lister(),
			specialistes: this.specialistesService.lister(),
			utilisateurs: this.specialistesService.listerUtilisateurs()
		}).subscribe({
			next: ({dispos, specialistes, utilisateurs}) => {
				this.specialistes = specialistes;
				this.utilisateurs = utilisateurs;
				const userMap = new Map(
					utilisateurs.map((u) => [
						u.idUtilisateur || '',
						[u.prenom, u.nom].filter(Boolean).join(' ').trim() ||
							u.courriel ||
							u.idUtilisateur ||
							'Utilisateur'
					])
				);
				const speMap = new Map(
					specialistes.map((s) => [
						s.idSpecialiste || '',
						userMap.get(s.idUtilisateur || '') || s.numeroOrdre || s.idSpecialiste || 'Spécialiste'
					])
				);

				this.disponibilites = dispos.map((d) => ({
					...d,
					heureDebut: this.versHeureInput(d.heureDebut as never) || undefined,
					heureFin: this.versHeureInput(d.heureFin as never) || undefined,
					specialisteLibelle: speMap.get(d.idSpecialiste || '') || '-',
					jourLibelle: this.libelleJour(d.jourSemaine)
				}));

				this.specialisteOptions = [
					{label: 'Tous les spécialistes', value: null},
					...specialistes
						.map((s) => ({
							label: speMap.get(s.idSpecialiste || '') || 'Spécialiste',
							value: s.idSpecialiste || null
						}))
						.filter((o) => !!o.value)
						.sort((a, b) => String(a.label).localeCompare(String(b.label), 'fr'))
				];

				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.disponibilites = [];
				this.disponibilitesFiltrees = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les disponibilités.'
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
		this.filtreSpecialiste = null;
		this.filtreJour = null;
		this.filtreActif = null;
		this.appliquerFiltres();
	}

	ouvrirCreation(): void {
		this.dialogMode = 'create';
		this.form = this.nouveauFormulaire();
		this.dialogVisible = true;
	}

	ouvrirDetail(item: DisponibiliteLigne): void {
		this.dialogMode = 'detail';
		this.form = {
			...item,
			heureDebut: this.versHeureInput(item.heureDebut),
			heureFin: this.versHeureInput(item.heureFin)
		};
		this.dialogVisible = true;
	}

	ouvrirRecap(item: DisponibiliteLigne): void {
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
		if (!this.form.idSpecialiste || this.form.jourSemaine == null) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champs requis',
				detail: 'Le spécialiste et le jour sont obligatoires.'
			});
			return;
		}
		if (!this.form.heureDebut || !this.form.heureFin) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champs requis',
				detail: 'Indiquez l’heure de début et de fin.'
			});
			return;
		}

		const debut = this.versHeureInput(this.form.heureDebut);
		const fin = this.versHeureInput(this.form.heureFin);
		if (!debut || !fin || fin <= debut) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Horaires invalides',
				detail: 'L’heure de fin doit être après l’heure de début.'
			});
			return;
		}

		const payload: DisponibiliteSpecialiste = {
			idDisponibilite: this.form.idDisponibilite,
			idSpecialiste: this.form.idSpecialiste,
			jourSemaine: Number(this.form.jourSemaine),
			heureDebut: this.normaliserHeure(this.form.heureDebut),
			heureFin: this.normaliserHeure(this.form.heureFin),
			dureeCreneau: Number(this.form.dureeCreneau ?? 30),
			estActive: this.form.estActive !== false
		};

		this.saving = true;
		const requete =
			this.dialogMode === 'create'
				? this.disponibilitesService.enregistrer(payload)
				: this.disponibilitesService.modifier(payload);

		requete.subscribe({
			next: () => {
				this.saving = false;
				this.dialogVisible = false;
				this.messageService.add({
					severity: 'success',
					summary: 'Succès',
					detail:
						this.dialogMode === 'create'
							? 'Disponibilité créée avec succès.'
							: 'Disponibilité mise à jour avec succès.'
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
							? 'Impossible de créer la disponibilité.'
							: 'Impossible de mettre à jour la disponibilité.'
				});
			}
		});
	}

	supprimer(item: DisponibiliteLigne): void {
		if (!item.idDisponibilite) return;
		this.confirmationService.confirm({
			header: 'Supprimer la disponibilité',
			message: `Supprimer le créneau ${item.jourLibelle || ''} (${item.heureDebut || ''} – ${item.heureFin || ''}) ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.disponibilitesService.supprimer(item.idDisponibilite!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimé',
							detail: 'La disponibilité a été supprimée.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer la disponibilité.'
						});
					}
				});
			}
		});
	}

	libelleJour(jour?: number | null): string {
		return JOURS.find((j) => j.value === jour)?.label || (jour != null ? String(jour) : '-');
	}

	formaterHeure(valeur?: string | number[] | Record<string, number> | null): string {
		const hhmm = this.versHeureInput(valeur);
		return hhmm || '-';
	}

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.disponibilitesFiltrees = this.disponibilites.filter((d) => {
			const speOk = !this.filtreSpecialiste || d.idSpecialiste === this.filtreSpecialiste;
			const jourOk = this.filtreJour == null || d.jourSemaine === this.filtreJour;
			const actifOk = !this.filtreActif || String(d.estActive !== false) === this.filtreActif;
			if (!speOk || !jourOk || !actifOk) return false;
			if (!terme) return true;
			const haystack = [
				d.specialisteLibelle,
				d.jourLibelle,
				d.heureDebut,
				d.heureFin,
				d.dureeCreneau
			]
				.filter(Boolean)
				.join(' ')
				.toLowerCase();
			return haystack.includes(terme);
		});
	}

	private mettreAJourKpis(): void {
		const total = this.disponibilites.length;
		const actives = this.disponibilites.filter((d) => d.estActive !== false).length;
		const specialistes = new Set(
			this.disponibilites.map((d) => d.idSpecialiste).filter(Boolean)
		).size;
		const jours = new Set(
			this.disponibilites.map((d) => d.jourSemaine).filter((j) => j != null)
		).size;

		this.kpis = [
			{
				label: 'Créneaux',
				value: this.formatNumber(total),
				icon: 'pi pi-calendar',
				tone: 'lime'
			},
			{
				label: 'Actifs',
				value: this.formatNumber(actives),
				icon: 'pi pi-check-circle',
				tone: 'teal'
			},
			{
				label: 'Spécialistes',
				value: this.formatNumber(specialistes),
				icon: 'pi pi-users',
				tone: 'blue'
			},
			{
				label: 'Jours couverts',
				value: this.formatNumber(jours),
				icon: 'pi pi-clock',
				tone: 'orange'
			}
		];
	}

	private nouveauFormulaire(): DisponibiliteSpecialiste {
		return {
			idSpecialiste: undefined,
			jourSemaine: 1,
			heureDebut: '08:00',
			heureFin: '12:00',
			dureeCreneau: 30,
			estActive: true
		};
	}

	private versHeureInput(valeur?: string | number[] | Record<string, number> | null): string {
		if (valeur == null || valeur === '') return '';
		if (Array.isArray(valeur)) {
			const h = Number(valeur[0] ?? 0);
			const m = Number(valeur[1] ?? 0);
			return `${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`;
		}
		if (typeof valeur === 'object') {
			const h = Number(
				(valeur as {hour?: number; hours?: number}).hour ??
					(valeur as {hours?: number}).hours ??
					0
			);
			const m = Number(
				(valeur as {minute?: number; minutes?: number}).minute ??
					(valeur as {minutes?: number}).minutes ??
					0
			);
			return `${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`;
		}
		const trim = String(valeur).trim();
		if (/^\d{2}:\d{2}/.test(trim)) return trim.slice(0, 5);
		return trim;
	}

	private normaliserHeure(valeur?: string | number[] | Record<string, number> | null): string {
		const hhmm = this.versHeureInput(valeur);
		if (!hhmm) return '';
		return /^\d{2}:\d{2}$/.test(hhmm) ? `${hhmm}:00` : hhmm.slice(0, 8);
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}
}
