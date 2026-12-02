import {CommonModule} from '@angular/common';
import {Component, OnInit} from '@angular/core';
import {FormsModule} from '@angular/forms';
import {ActivatedRoute} from '@angular/router';
import {forkJoin} from 'rxjs';
import {ConfirmationService, MessageService} from 'primeng/api';
import {ButtonModule} from 'primeng/button';
import {ConfirmDialogModule} from 'primeng/confirmdialog';
import {DatePickerModule} from 'primeng/datepicker';
import {DialogModule} from 'primeng/dialog';
import {IconFieldModule} from 'primeng/iconfield';
import {InputIconModule} from 'primeng/inputicon';
import {InputNumberModule} from 'primeng/inputnumber';
import {InputTextModule} from 'primeng/inputtext';
import {SelectModule} from 'primeng/select';
import {TableModule} from 'primeng/table';
import {TextareaModule} from 'primeng/textarea';
import {ToastModule} from 'primeng/toast';
import {Client, ClientsService} from '../../../services/clients.service';
import {RendezVous, RendezVousService} from '../../../services/rendez-vous.service';
import {
	Specialiste,
	SpecialistesService,
	UtilisateurOption
} from '../../../services/specialistes.service';

type RendezVousMode = 'tous' | 'attente' | 'confirmes' | 'annulations';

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

interface RendezVousLigne extends RendezVous {
	patientLibelle?: string;
	specialisteLibelle?: string;
	statutNormalise?: string;
}

const STATUTS_PAR_MODE: Record<Exclude<RendezVousMode, 'tous'>, string[]> = {
	attente: ['EN_ATTENTE'],
	confirmes: ['CONFIRME', 'CONFIRMEE'],
	annulations: ['ANNULE', 'ANNULEE']
};

const TRANSITIONS: Record<string, string[]> = {
	EN_ATTENTE: ['CONFIRME', 'ANNULE'],
	CONFIRME: ['ANNULE', 'TERMINE'],
	CONFIRMEE: ['ANNULE', 'TERMINE']
};

@Component({
	selector: 'app-liste-rendez-vous',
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
		DatePickerModule,
		ToastModule,
		ConfirmDialogModule
	],
	providers: [MessageService, ConfirmationService],
	templateUrl: './liste-rendez-vous.html',
	styleUrl: './liste-rendez-vous.scss'
})
export class ListeRendezVous implements OnInit {
	mode: RendezVousMode = 'tous';
	loading = true;
	saving = false;
	rendezVous: RendezVousLigne[] = [];
	rendezVousFiltres: RendezVousLigne[] = [];
	clients: Client[] = [];
	specialistes: Specialiste[] = [];
	utilisateurs: UtilisateurOption[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	filtreStatut: string | null = null;
	filtreMode: string | null = null;
	filtreSpecialiste: string | null = null;
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: RendezVous = this.nouveauFormulaire();
	dateRdv: Date | null = null;
	patientOptions: OptionItem[] = [];
	specialisteOptions: OptionItem[] = [];
	recapVisible = false;
	recap: RendezVousLigne | null = null;

	readonly statutFilterOptions: OptionItem[] = [
		{label: 'Tous les statuts', value: null},
		{label: 'En attente', value: 'EN_ATTENTE'},
		{label: 'Confirmé', value: 'CONFIRME'},
		{label: 'Annulé', value: 'ANNULE'},
		{label: 'Terminé', value: 'TERMINE'}
	];

	readonly statutFormOptions: OptionItem[] = this.statutFilterOptions.slice(1);

	readonly modeOptions: OptionItem[] = [
		{label: 'Tous les modes', value: null},
		{label: 'Présentiel', value: 'PRESENTIEL'},
		{label: 'Téléconsultation', value: 'TELECONSULTATION'}
	];

	readonly modeFormOptions: OptionItem[] = this.modeOptions.slice(1);

	constructor(
		private readonly route: ActivatedRoute,
		private readonly rendezVousService: RendezVousService,
		private readonly clientsService: ClientsService,
		private readonly specialistesService: SpecialistesService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		this.route.data.subscribe((data) => {
			const mode = (data['mode'] as RendezVousMode) || 'tous';
			const changed = mode !== this.mode;
			this.mode = mode;
			if (changed) {
				this.filtreStatut = null;
				this.recherche = '';
			}
			if (changed || this.rendezVous.length === 0) {
				this.charger();
			} else {
				this.appliquerFiltres();
				this.mettreAJourKpis();
			}
		});
	}

	get titrePage(): string {
		switch (this.mode) {
			case 'attente':
				return 'Demandes en attente';
			case 'confirmes':
				return 'Rendez-vous confirmés';
			case 'annulations':
				return 'Annulations';
			default:
				return 'Tous les rendez-vous';
		}
	}

	get sousTitrePage(): string {
		switch (this.mode) {
			case 'attente':
				return 'Demandes à confirmer ou à refuser.';
			case 'confirmes':
				return 'Rendez-vous confirmés à venir ou en cours.';
			case 'annulations':
				return 'Historique des rendez-vous annulés.';
			default:
				return 'Planifiez et suivez les consultations des patients.';
		}
	}

	get dialogTitre(): string {
		return this.dialogMode === 'create' ? 'Nouveau rendez-vous' : 'Fiche rendez-vous';
	}

	get peutCreer(): boolean {
		return this.mode === 'tous' || this.mode === 'attente';
	}

	get statutFiltreVisible(): boolean {
		return this.mode === 'tous';
	}

	charger(): void {
		this.loading = true;
		forkJoin({
			rdvs: this.rendezVousService.lister(),
			clients: this.clientsService.lister(),
			specialistes: this.specialistesService.lister(),
			utilisateurs: this.specialistesService.listerUtilisateurs()
		}).subscribe({
			next: ({rdvs, clients, specialistes, utilisateurs}) => {
				this.clients = clients;
				this.specialistes = specialistes;
				this.utilisateurs = utilisateurs;

				const patientMap = new Map(
					clients.map((c) => [c.idUtilisateur || '', this.libellePersonne(c)])
				);
				const userMap = new Map(
					utilisateurs.map((u) => [u.idUtilisateur || '', this.libellePersonne(u)])
				);
				const speMap = new Map(
					specialistes.map((s) => [
						s.idSpecialiste || '',
						userMap.get(s.idUtilisateur || '') || s.numeroOrdre || 'Spécialiste'
					])
				);

				this.rendezVous = rdvs.map((r) => ({
					...r,
					heureDebut: this.versHeureInput(r.heureDebut) || undefined,
					heureFin: this.versHeureInput(r.heureFin) || undefined,
					dateRendezVous: this.versDateInput(r.dateRendezVous),
					patientLibelle: patientMap.get(r.idUtilisateur || '') || userMap.get(r.idUtilisateur || '') || '-',
					specialisteLibelle: speMap.get(r.idSpecialiste || '') || '-',
					statutNormalise: this.normaliserStatut(r.statut)
				}));

				this.patientOptions = clients
					.map((c) => ({
						label: this.libellePersonne(c),
						value: c.idUtilisateur || null
					}))
					.filter((o) => !!o.value)
					.sort((a, b) => a.label.localeCompare(b.label, 'fr'));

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
				this.rendezVous = [];
				this.rendezVousFiltres = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les rendez-vous.'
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
		this.filtreMode = null;
		this.filtreSpecialiste = null;
		this.appliquerFiltres();
	}

	ouvrirCreation(): void {
		this.dialogMode = 'create';
		this.form = this.nouveauFormulaire();
		this.dateRdv = new Date();
		this.dialogVisible = true;
	}

	ouvrirDetail(item: RendezVousLigne): void {
		this.dialogMode = 'detail';
		this.form = {
			...item,
			heureDebut: this.versHeureInput(item.heureDebut),
			heureFin: this.versHeureInput(item.heureFin)
		};
		this.dateRdv = this.parseDate(item.dateRendezVous);
		this.dialogVisible = true;
	}

	ouvrirRecap(item: RendezVousLigne): void {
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
		if (!this.form.idUtilisateur || !this.form.idSpecialiste || !this.dateRdv) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champs requis',
				detail: 'Patient, spécialiste et date sont obligatoires.'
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

		const payload: RendezVous = {
			idRendezVous: this.form.idRendezVous,
			numeroRendezVous:
				this.form.numeroRendezVous?.trim() ||
				(this.dialogMode === 'create' ? this.genererNumero() : undefined),
			idUtilisateur: this.form.idUtilisateur,
			idSpecialiste: this.form.idSpecialiste,
			dateRendezVous: this.formatDateApi(this.dateRdv),
			heureDebut: this.normaliserHeure(debut),
			heureFin: this.normaliserHeure(fin),
			motif: this.form.motif?.trim() || undefined,
			modeConsultation: this.form.modeConsultation || 'PRESENTIEL',
			statut: this.normaliserStatut(this.form.statut) || 'EN_ATTENTE',
			montant: this.form.montant ?? undefined
		};

		this.saving = true;
		const requete =
			this.dialogMode === 'create'
				? this.rendezVousService.enregistrer(payload)
				: this.rendezVousService.modifier(payload);

		requete.subscribe({
			next: () => {
				this.saving = false;
				this.dialogVisible = false;
				this.messageService.add({
					severity: 'success',
					summary: 'Succès',
					detail:
						this.dialogMode === 'create'
							? 'Rendez-vous créé avec succès.'
							: 'Rendez-vous mis à jour avec succès.'
				});
				this.charger();
			},
			error: (err) => {
				this.saving = false;
				const detail =
					err?.error?.message ||
					err?.error?.detail ||
					(typeof err?.error === 'string' ? err.error : null) ||
					(this.dialogMode === 'create'
						? 'Impossible de créer le rendez-vous (créneau peut-être déjà pris).'
						: 'Impossible de mettre à jour le rendez-vous.');
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail
				});
			}
		});
	}

	supprimer(item: RendezVousLigne): void {
		if (!item.idRendezVous) return;
		this.confirmationService.confirm({
			header: 'Supprimer le rendez-vous',
			message: `Supprimer définitivement ${item.numeroRendezVous || 'ce rendez-vous'} ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.rendezVousService.supprimer(item.idRendezVous!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimé',
							detail: 'Le rendez-vous a été supprimé.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer le rendez-vous.'
						});
					}
				});
			}
		});
	}

	transitionsPour(item: RendezVousLigne): string[] {
		return TRANSITIONS[this.normaliserStatut(item.statut)] || [];
	}

	changerStatut(item: RendezVousLigne, statut: string): void {
		if (!item.idRendezVous) return;
		const payload: RendezVous = {
			...item,
			heureDebut: this.normaliserHeure(item.heureDebut),
			heureFin: this.normaliserHeure(item.heureFin),
			statut: this.normaliserStatut(statut)
		};
		this.rendezVousService.modifier(payload).subscribe({
			next: () => {
				this.messageService.add({
					severity: 'success',
					summary: 'Statut mis à jour',
					detail: `Rendez-vous passé à « ${this.libelleStatut(statut)} ».`
				});
				this.charger();
			},
			error: (err) => {
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail:
						err?.error?.message ||
						err?.error?.detail ||
						'Impossible de changer le statut.'
				});
			}
		});
	}

	libelleStatut(statut?: string): string {
		switch (this.normaliserStatut(statut)) {
			case 'EN_ATTENTE':
				return 'En attente';
			case 'CONFIRME':
				return 'Confirmé';
			case 'ANNULE':
				return 'Annulé';
			case 'TERMINE':
				return 'Terminé';
			default:
				return statut || 'Inconnu';
		}
	}

	classeStatut(statut?: string): string {
		switch (this.normaliserStatut(statut)) {
			case 'CONFIRME':
			case 'TERMINE':
				return 'ok';
			case 'ANNULE':
				return 'ko';
			case 'EN_ATTENTE':
				return 'warn';
			default:
				return 'muted';
		}
	}

	libelleMode(mode?: string): string {
		switch ((mode || '').toUpperCase()) {
			case 'PRESENTIEL':
				return 'Présentiel';
			case 'TELECONSULTATION':
			case 'VISIO':
				return 'Téléconsultation';
			default:
				return mode || '-';
		}
	}

	formaterDate(valeur?: string | null): string {
		if (!valeur) return '-';
		const d = this.parseDate(valeur);
		if (!d) return String(valeur);
		return new Intl.DateTimeFormat('fr-FR', {dateStyle: 'medium'}).format(d);
	}

	formaterHeure(valeur?: string | number[] | Record<string, number> | null): string {
		return this.versHeureInput(valeur) || '-';
	}

	formaterMontant(valeur?: number | null): string {
		if (valeur == null) return '-';
		return new Intl.NumberFormat('fr-FR', {
			style: 'currency',
			currency: 'XOF',
			maximumFractionDigits: 0
		}).format(valeur);
	}

	get specialisteFormOptions(): OptionItem[] {
		return this.specialisteOptions.filter((o) => o.value != null);
	}

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		const modeStatuts = this.mode === 'tous' ? null : STATUTS_PAR_MODE[this.mode];

		this.rendezVousFiltres = this.rendezVous.filter((r) => {
			const statut = this.normaliserStatut(r.statut);
			if (modeStatuts && !modeStatuts.includes(statut)) return false;
			if (this.filtreStatut) {
				const f = this.normaliserStatut(this.filtreStatut);
				if (statut !== f) return false;
			}
			if (this.filtreMode && (r.modeConsultation || '').toUpperCase() !== this.filtreMode) {
				return false;
			}
			if (this.filtreSpecialiste && r.idSpecialiste !== this.filtreSpecialiste) return false;
			if (!terme) return true;
			const haystack = [
				r.numeroRendezVous,
				r.patientLibelle,
				r.specialisteLibelle,
				r.motif,
				r.modeConsultation,
				r.statut
			]
				.filter(Boolean)
				.join(' ')
				.toLowerCase();
			return haystack.includes(terme);
		});
	}

	private mettreAJourKpis(): void {
		const mode = this.mode;
		const base =
			mode === 'tous'
				? this.rendezVous
				: this.rendezVous.filter((r) =>
						STATUTS_PAR_MODE[mode].includes(this.normaliserStatut(r.statut))
					);
		const total = base.length;
		const attente = this.rendezVous.filter(
			(r) => this.normaliserStatut(r.statut) === 'EN_ATTENTE'
		).length;
		const confirmes = this.rendezVous.filter((r) =>
			['CONFIRME', 'CONFIRMEE'].includes(this.normaliserStatut(r.statut))
		).length;
		const annules = this.rendezVous.filter((r) =>
			['ANNULE', 'ANNULEE'].includes(this.normaliserStatut(r.statut))
		).length;

		this.kpis = [
			{
				label: this.mode === 'tous' ? 'Total RDV' : 'Dans cette vue',
				value: this.formatNumber(total),
				icon: 'pi pi-calendar',
				tone: 'lime'
			},
			{
				label: 'En attente',
				value: this.formatNumber(attente),
				icon: 'pi pi-clock',
				tone: 'orange'
			},
			{
				label: 'Confirmés',
				value: this.formatNumber(confirmes),
				icon: 'pi pi-check-circle',
				tone: 'teal'
			},
			{
				label: 'Annulés',
				value: this.formatNumber(annules),
				icon: 'pi pi-times-circle',
				tone: 'blue'
			}
		];
	}

	private nouveauFormulaire(): RendezVous {
		return {
			numeroRendezVous: '',
			idUtilisateur: undefined,
			idSpecialiste: undefined,
			dateRendezVous: undefined,
			heureDebut: '09:00',
			heureFin: '09:30',
			motif: '',
			modeConsultation: 'PRESENTIEL',
			statut: 'EN_ATTENTE',
			montant: undefined
		};
	}

	private genererNumero(): string {
		const stamp = Date.now().toString().slice(-8);
		return `RDV-${stamp}`;
	}

	private normaliserStatut(statut?: string): string {
		const s = (statut || '').toUpperCase();
		if (s === 'CONFIRMEE') return 'CONFIRME';
		if (s === 'ANNULEE') return 'ANNULE';
		return s;
	}

	private libellePersonne(p: {prenom?: string; nom?: string; courriel?: string; telephone?: string; idUtilisateur?: string}): string {
		const nom = [p.prenom, p.nom].filter(Boolean).join(' ').trim();
		return nom || p.courriel || p.telephone || p.idUtilisateur || 'Utilisateur';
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
				(valeur as {hour?: number}).hour ?? (valeur as {hours?: number}).hours ?? 0
			);
			const m = Number(
				(valeur as {minute?: number}).minute ?? (valeur as {minutes?: number}).minutes ?? 0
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

	private versDateInput(valeur?: string | number[] | null): string | undefined {
		if (valeur == null || valeur === '') return undefined;
		if (Array.isArray(valeur) && valeur.length >= 3) {
			const [y, m, d] = valeur;
			return `${y}-${String(m).padStart(2, '0')}-${String(d).padStart(2, '0')}`;
		}
		const s = String(valeur);
		if (/^\d{4}-\d{2}-\d{2}/.test(s)) return s.slice(0, 10);
		return s;
	}

	private parseDate(valeur?: string | null): Date | null {
		const iso = this.versDateInput(valeur);
		if (!iso) return null;
		const d = new Date(`${iso}T00:00:00`);
		return Number.isNaN(d.getTime()) ? null : d;
	}

	private formatDateApi(date: Date): string {
		const y = date.getFullYear();
		const m = String(date.getMonth() + 1).padStart(2, '0');
		const d = String(date.getDate()).padStart(2, '0');
		return `${y}-${m}-${d}`;
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}
}
