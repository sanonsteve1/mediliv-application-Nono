import {CommonModule} from '@angular/common';
import {Component, OnInit} from '@angular/core';
import {FormsModule} from '@angular/forms';
import {ActivatedRoute} from '@angular/router';
import {forkJoin, of, switchMap} from 'rxjs';
import {ConfirmationService, MessageService} from 'primeng/api';
import {ButtonModule} from 'primeng/button';
import {ConfirmDialogModule} from 'primeng/confirmdialog';
import {DialogModule} from 'primeng/dialog';
import {IconFieldModule} from 'primeng/iconfield';
import {InputIconModule} from 'primeng/inputicon';
import {InputNumberModule} from 'primeng/inputnumber';
import {InputTextModule} from 'primeng/inputtext';
import {MultiSelectModule} from 'primeng/multiselect';
import {SelectModule} from 'primeng/select';
import {TableModule} from 'primeng/table';
import {TextareaModule} from 'primeng/textarea';
import {ToastModule} from 'primeng/toast';
import {
	Specialiste,
	SpecialistesService,
	UtilisateurOption
} from '../../../services/specialistes.service';
import {Specialite, SpecialitesService} from '../../../services/specialites.service';
import {
	SpecialisteSpecialite,
	SpecialisteSpecialiteService
} from '../../../services/specialiste-specialite.service';

type SpecialistesMode = 'liste' | 'validation';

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

interface SpecialisteLigne extends Specialiste {
	utilisateurLibelle?: string;
	specialitesLibelle?: string;
	specialiteIds?: string[];
}

@Component({
	selector: 'app-liste-specialistes',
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
		MultiSelectModule,
		DialogModule,
		ToastModule,
		ConfirmDialogModule
	],
	providers: [MessageService, ConfirmationService],
	templateUrl: './liste-specialistes.html',
	styleUrl: './liste-specialistes.scss'
})
export class ListeSpecialistes implements OnInit {
	mode: SpecialistesMode = 'liste';
	loading = true;
	saving = false;
	specialistes: SpecialisteLigne[] = [];
	specialistesFiltres: SpecialisteLigne[] = [];
	utilisateurs: UtilisateurOption[] = [];
	specialites: Specialite[] = [];
	liens: SpecialisteSpecialite[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	filtreValidation: string | null = null;
	filtreActif: string | null = null;
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: Specialiste = this.nouveauFormulaire();
	formSpecialiteIds: string[] = [];
	utilisateurOptions: OptionItem[] = [];
	specialiteOptions: OptionItem[] = [];
	recapVisible = false;
	recap: SpecialisteLigne | null = null;

	readonly validationOptions: OptionItem[] = [
		{label: 'Tous les statuts', value: null},
		{label: 'En attente', value: 'EN_ATTENTE'},
		{label: 'Validé', value: 'VALIDE'},
		{label: 'Refusé', value: 'REFUSE'}
	];

	readonly validationFormOptions: OptionItem[] = this.validationOptions.slice(1);

	readonly actifOptions: OptionItem[] = [
		{label: 'Tous', value: null},
		{label: 'Actifs', value: 'true'},
		{label: 'Inactifs', value: 'false'}
	];

	constructor(
		private readonly route: ActivatedRoute,
		private readonly specialistesService: SpecialistesService,
		private readonly specialitesService: SpecialitesService,
		private readonly liensService: SpecialisteSpecialiteService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		this.route.data.subscribe((data) => {
			const mode = (data['mode'] as SpecialistesMode) || 'liste';
			const modeChange = mode !== this.mode;
			this.mode = mode;
			if (mode === 'validation') {
				this.filtreValidation = 'EN_ATTENTE';
			} else if (modeChange) {
				this.filtreValidation = null;
			}
			if (modeChange || this.specialistes.length === 0) {
				this.charger();
			} else {
				this.appliquerFiltres();
				this.mettreAJourKpis();
			}
		});
	}

	get pageTitre(): string {
		return this.mode === 'validation' ? 'Validation des profils' : 'Liste des spécialistes';
	}

	get pageSousTitre(): string {
		return this.mode === 'validation'
			? 'Examinez et validez les profils spécialistes en attente.'
			: 'Gérez les profils, tarifs et spécialités des praticiens.';
	}

	get dialogTitre(): string {
		return this.dialogMode === 'create' ? 'Nouveau spécialiste' : 'Fiche spécialiste';
	}

	charger(): void {
		this.loading = true;
		forkJoin({
			specialistes: this.specialistesService.lister(),
			utilisateurs: this.specialistesService.listerUtilisateurs(),
			specialites: this.specialitesService.lister(),
			liens: this.liensService.lister()
		}).subscribe({
			next: ({specialistes, utilisateurs, specialites, liens}) => {
				this.utilisateurs = utilisateurs;
				this.specialites = specialites;
				this.liens = liens;
				const userMap = new Map(
					utilisateurs.map((u) => [u.idUtilisateur || '', this.libelleUtilisateur(u)])
				);
				const specialiteMap = new Map(
					specialites.map((s) => [s.idSpecialite || '', s.nom || 'Spécialité'])
				);
				const liensParSpecialiste = new Map<string, string[]>();
				for (const lien of liens) {
					const id = lien.idSpecialiste || '';
					if (!id || !lien.idSpecialite) continue;
					const list = liensParSpecialiste.get(id) || [];
					list.push(lien.idSpecialite);
					liensParSpecialiste.set(id, list);
				}

				this.specialistes = specialistes.map((s) => {
					const ids = liensParSpecialiste.get(s.idSpecialiste || '') || [];
					return {
						...s,
						utilisateurLibelle: userMap.get(s.idUtilisateur || '') || '-',
						specialiteIds: ids,
						specialitesLibelle: ids.map((id) => specialiteMap.get(id) || id).join(', ') || '-'
					};
				});

				this.utilisateurOptions = utilisateurs
					.map((u) => ({
						label: this.libelleUtilisateur(u),
						value: u.idUtilisateur || null
					}))
					.filter((o) => !!o.value)
					.sort((a, b) => a.label.localeCompare(b.label, 'fr'));

				this.specialiteOptions = specialites
					.filter((s) => s.estActive !== false)
					.map((s) => ({
						label: s.nom || 'Spécialité',
						value: s.idSpecialite || null
					}))
					.filter((o) => !!o.value)
					.sort((a, b) => a.label.localeCompare(b.label, 'fr'));

				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.specialistes = [];
				this.specialistesFiltres = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les spécialistes.'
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
		this.filtreValidation = this.mode === 'validation' ? 'EN_ATTENTE' : null;
		this.filtreActif = null;
		this.appliquerFiltres();
	}

	ouvrirCreation(): void {
		this.dialogMode = 'create';
		this.form = this.nouveauFormulaire();
		this.formSpecialiteIds = [];
		this.dialogVisible = true;
	}

	ouvrirDetail(specialiste: SpecialisteLigne): void {
		this.dialogMode = 'detail';
		this.form = {...specialiste};
		this.formSpecialiteIds = [...(specialiste.specialiteIds || [])];
		this.dialogVisible = true;
	}

	ouvrirRecap(specialiste: SpecialisteLigne): void {
		this.recap = specialiste;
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
		if (!this.form.idUtilisateur) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champs requis',
				detail: 'Sélectionnez un utilisateur.'
			});
			return;
		}

		const payload: Specialiste = {
			...this.form,
			numeroOrdre: this.form.numeroOrdre?.trim() || undefined,
			biographie: this.form.biographie?.trim() || undefined,
			experience: this.form.experience ?? undefined,
			tarifConsultation: this.form.tarifConsultation ?? undefined,
			statutValidation: this.form.statutValidation || 'EN_ATTENTE',
			estActif: !!this.form.estActif
		};

		this.saving = true;
		const requete =
			this.dialogMode === 'create'
				? this.specialistesService.enregistrer(payload)
				: this.specialistesService.modifier(payload);

		requete
			.pipe(
				switchMap((saved) => {
					const id = saved.idSpecialiste || payload.idSpecialiste;
					if (!id) return of(saved);
					return this.synchroniserSpecialites(id).pipe(switchMap(() => of(saved)));
				})
			)
			.subscribe({
				next: () => {
					this.saving = false;
					this.dialogVisible = false;
					this.messageService.add({
						severity: 'success',
						summary: 'Succès',
						detail:
							this.dialogMode === 'create'
								? 'Spécialiste créé avec succès.'
								: 'Spécialiste mis à jour avec succès.'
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
								? 'Impossible de créer le spécialiste.'
								: 'Impossible de mettre à jour le spécialiste.'
					});
				}
			});
	}

	supprimer(specialiste: SpecialisteLigne): void {
		if (!specialiste.idSpecialiste) return;
		this.confirmationService.confirm({
			header: 'Supprimer le spécialiste',
			message: `Supprimer définitivement ${specialiste.utilisateurLibelle || 'ce spécialiste'} ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.specialistesService.supprimer(specialiste.idSpecialiste!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimé',
							detail: 'Le spécialiste a été supprimé.'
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

	valider(specialiste: SpecialisteLigne): void {
		this.changerValidation(specialiste, 'VALIDE', true);
	}

	refuser(specialiste: SpecialisteLigne): void {
		this.changerValidation(specialiste, 'REFUSE', false);
	}

	peutValider(specialiste: SpecialisteLigne): boolean {
		const s = (specialiste.statutValidation || '').toUpperCase();
		return s === 'EN_ATTENTE' || s === 'REFUSE';
	}

	peutRefuser(specialiste: SpecialisteLigne): boolean {
		const s = (specialiste.statutValidation || '').toUpperCase();
		return s === 'EN_ATTENTE' || s === 'VALIDE';
	}

	libelleValidation(statut?: string): string {
		switch ((statut || '').toUpperCase()) {
			case 'VALIDE':
			case 'VALIDEE':
				return 'Validé';
			case 'REFUSE':
			case 'REFUSEE':
				return 'Refusé';
			case 'EN_ATTENTE':
				return 'En attente';
			default:
				return statut || 'Inconnu';
		}
	}

	classeValidation(statut?: string): string {
		switch ((statut || '').toUpperCase()) {
			case 'VALIDE':
			case 'VALIDEE':
				return 'ok';
			case 'REFUSE':
			case 'REFUSEE':
				return 'ko';
			case 'EN_ATTENTE':
				return 'warn';
			default:
				return 'muted';
		}
	}

	formaterMontant(valeur?: number | null): string {
		if (valeur == null) return '-';
		return new Intl.NumberFormat('fr-FR', {
			style: 'currency',
			currency: 'XOF',
			maximumFractionDigits: 0
		}).format(valeur);
	}

	private changerValidation(
		specialiste: SpecialisteLigne,
		statutValidation: string,
		estActif: boolean
	): void {
		if (!specialiste.idSpecialiste) return;
		const payload: Specialiste = {
			...specialiste,
			statutValidation,
			estActif
		};
		this.specialistesService.modifier(payload).subscribe({
			next: () => {
				this.messageService.add({
					severity: 'success',
					summary: 'Profil mis à jour',
					detail:
						statutValidation === 'VALIDE'
							? 'Le profil a été validé.'
							: 'Le profil a été refusé.'
				});
				this.charger();
			},
			error: () => {
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de mettre à jour le statut de validation.'
				});
			}
		});
	}

	private synchroniserSpecialites(idSpecialiste: string) {
		const actuels = this.liens
			.filter((l) => l.idSpecialiste === idSpecialiste)
			.map((l) => l.idSpecialite || '');
		const cibles = this.formSpecialiteIds.filter(Boolean);
		const aAjouter = cibles.filter((id) => !actuels.includes(id));
		const aRetirer = actuels.filter((id) => !cibles.includes(id));

		const ops = [
			...aAjouter.map((idSpecialite) =>
				this.liensService.enregistrer({idSpecialiste, idSpecialite})
			),
			...aRetirer.map((idSpecialite) => this.liensService.supprimer(idSpecialiste, idSpecialite))
		];
		return ops.length ? forkJoin(ops) : of([]);
	}

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.specialistesFiltres = this.specialistes.filter((s) => {
			const validationOk =
				!this.filtreValidation ||
				(s.statutValidation || '').toUpperCase() === this.filtreValidation;
			const actifOk =
				!this.filtreActif ||
				String(!!s.estActif) === this.filtreActif;
			if (!validationOk || !actifOk) return false;
			if (!terme) return true;
			const haystack = [
				s.utilisateurLibelle,
				s.numeroOrdre,
				s.biographie,
				s.specialitesLibelle,
				s.statutValidation
			]
				.filter(Boolean)
				.join(' ')
				.toLowerCase();
			return haystack.includes(terme);
		});
	}

	private mettreAJourKpis(): void {
		const total = this.specialistes.length;
		const enAttente = this.specialistes.filter(
			(s) => (s.statutValidation || '').toUpperCase() === 'EN_ATTENTE'
		).length;
		const valides = this.specialistes.filter((s) =>
			['VALIDE', 'VALIDEE'].includes((s.statutValidation || '').toUpperCase())
		).length;
		const actifs = this.specialistes.filter((s) => !!s.estActif).length;

		this.kpis = [
			{
				label: 'Total profils',
				value: this.formatNumber(total),
				icon: 'pi pi-user',
				tone: 'lime'
			},
			{
				label: 'En attente',
				value: this.formatNumber(enAttente),
				icon: 'pi pi-clock',
				tone: 'orange'
			},
			{
				label: 'Validés',
				value: this.formatNumber(valides),
				icon: 'pi pi-shield',
				tone: 'teal'
			},
			{
				label: 'Actifs',
				value: this.formatNumber(actifs),
				icon: 'pi pi-check-circle',
				tone: 'blue'
			}
		];
	}

	private nouveauFormulaire(): Specialiste {
		return {
			idUtilisateur: undefined,
			numeroOrdre: '',
			biographie: '',
			experience: undefined,
			tarifConsultation: undefined,
			statutValidation: 'EN_ATTENTE',
			estActif: false
		};
	}

	private libelleUtilisateur(u: UtilisateurOption): string {
		const nom = [u.prenom, u.nom].filter(Boolean).join(' ').trim();
		return nom || u.courriel || u.telephone || u.idUtilisateur || 'Utilisateur';
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}
}
