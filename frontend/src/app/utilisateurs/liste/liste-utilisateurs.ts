import {CommonModule} from '@angular/common';
import {Component, OnInit} from '@angular/core';
import {FormsModule} from '@angular/forms';
import {forkJoin} from 'rxjs';
import {ConfirmationService, MessageService} from 'primeng/api';
import {ButtonModule} from 'primeng/button';
import {ConfirmDialogModule} from 'primeng/confirmdialog';
import {DatePickerModule} from 'primeng/datepicker';
import {DialogModule} from 'primeng/dialog';
import {IconFieldModule} from 'primeng/iconfield';
import {InputIconModule} from 'primeng/inputicon';
import {InputTextModule} from 'primeng/inputtext';
import {PasswordModule} from 'primeng/password';
import {SelectModule} from 'primeng/select';
import {TableModule} from 'primeng/table';
import {ToastModule} from 'primeng/toast';
import {
	RoleApp,
	UtilisateurAdmin,
	UtilisateurRole,
	UtilisateursService
} from '../../../services/utilisateurs.service';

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

interface UtilisateurLigne extends UtilisateurAdmin {
	rolesLibelle?: string;
	roleIds?: string[];
}

@Component({
	selector: 'app-liste-utilisateurs',
	standalone: true,
	imports: [
		CommonModule,
		FormsModule,
		TableModule,
		ButtonModule,
		InputTextModule,
		PasswordModule,
		IconFieldModule,
		InputIconModule,
		SelectModule,
		DialogModule,
		DatePickerModule,
		ToastModule,
		ConfirmDialogModule
	],
	providers: [MessageService, ConfirmationService],
	templateUrl: './liste-utilisateurs.html',
	styleUrl: './liste-utilisateurs.scss'
})
export class ListeUtilisateurs implements OnInit {
	loading = true;
	saving = false;
	utilisateurs: UtilisateurLigne[] = [];
	utilisateursFiltres: UtilisateurLigne[] = [];
	roles: RoleApp[] = [];
	autorisations: UtilisateurRole[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	filtreStatut: string | null = null;
	filtreRole: string | null = null;
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: UtilisateurAdmin = this.nouveauFormulaire();
	dateNaissance: Date | null = null;
	roleInitial: string | null = null;
	roleOptions: OptionItem[] = [{label: 'Tous les rôles', value: null}];
	recapVisible = false;
	recap: UtilisateurLigne | null = null;

	readonly statutOptions: OptionItem[] = [
		{label: 'Tous les statuts', value: null},
		{label: 'Actif', value: 'ACTIF'},
		{label: 'Inactif', value: 'INACTIF'}
	];

	readonly statutFormOptions: OptionItem[] = this.statutOptions.slice(1);

	readonly sexeOptions: OptionItem[] = [
		{label: 'Non renseigné', value: null},
		{label: 'Homme', value: 'HOMME'},
		{label: 'Femme', value: 'FEMME'},
		{label: 'Autre', value: 'AUTRE'}
	];

	constructor(
		private readonly utilisateursService: UtilisateursService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		this.charger();
	}

	get dialogTitre(): string {
		return this.dialogMode === 'create' ? 'Nouvel utilisateur' : 'Fiche utilisateur';
	}

	get roleFormOptions(): OptionItem[] {
		return this.roleOptions.filter((o) => o.value != null);
	}

	charger(): void {
		this.loading = true;
		forkJoin({
			utilisateurs: this.utilisateursService.lister(),
			roles: this.utilisateursService.listerRoles(),
			autorisations: this.utilisateursService.listerAutorisations()
		}).subscribe({
			next: ({utilisateurs, roles, autorisations}) => {
				this.roles = roles;
				this.autorisations = autorisations;
				const roleMap = new Map(roles.map((r) => [r.idRole || '', r.nomRole || '']));
				const rolesParUser = new Map<string, string[]>();
				for (const a of autorisations) {
					const uid = a.idUtilisateur || '';
					const nom = roleMap.get(a.idRole || '');
					if (!uid || !nom) continue;
					const list = rolesParUser.get(uid) || [];
					list.push(nom);
					rolesParUser.set(uid, list);
				}

				this.utilisateurs = utilisateurs.map((u) => {
					const noms = (rolesParUser.get(u.idUtilisateur || '') || []).sort((a, b) =>
						a.localeCompare(b, 'fr')
					);
					return {
						...u,
						rolesLibelle: noms.length ? noms.join(', ') : '-',
						roleIds: (autorisations || [])
							.filter((a) => a.idUtilisateur === u.idUtilisateur)
							.map((a) => a.idRole || '')
							.filter(Boolean)
					};
				});

				this.roleOptions = [
					{label: 'Tous les rôles', value: null},
					...roles
						.map((r) => ({label: r.nomRole || 'Rôle', value: r.idRole || null}))
						.filter((o) => !!o.value)
						.sort((a, b) => a.label.localeCompare(b.label, 'fr'))
				];

				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.utilisateurs = [];
				this.utilisateursFiltres = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les utilisateurs.'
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
		this.filtreRole = null;
		this.appliquerFiltres();
	}

	ouvrirCreation(): void {
		this.dialogMode = 'create';
		this.form = this.nouveauFormulaire();
		this.dateNaissance = null;
		this.roleInitial = this.roleFormOptions.find((o) => o.label === 'CLIENT')?.value || null;
		this.dialogVisible = true;
	}

	ouvrirDetail(item: UtilisateurLigne): void {
		this.dialogMode = 'detail';
		this.form = {...item, motDePasse: ''};
		this.dateNaissance = this.parseDate(item.dateNaissance);
		this.roleInitial = null;
		this.dialogVisible = true;
	}

	ouvrirRecap(item: UtilisateurLigne): void {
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
		if (!this.form.nom?.trim() || !this.form.prenom?.trim() || !this.form.telephone?.trim()) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champs requis',
				detail: 'Nom, prénom et téléphone sont obligatoires.'
			});
			return;
		}
		if (this.dialogMode === 'create' && !this.form.motDePasse?.trim()) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Mot de passe requis',
				detail: 'Le mot de passe est obligatoire à la création.'
			});
			return;
		}

		const payload: UtilisateurAdmin = {
			idUtilisateur: this.form.idUtilisateur,
			nom: this.form.nom.trim(),
			prenom: this.form.prenom.trim(),
			telephone: this.form.telephone.trim(),
			courriel: this.form.courriel?.trim() || undefined,
			motDePasse: this.form.motDePasse?.trim() || undefined,
			sexe: this.form.sexe || undefined,
			statut: this.form.statut || 'ACTIF',
			dateNaissance: this.dateNaissance ? this.formatDateApi(this.dateNaissance) : undefined
		};

		this.saving = true;
		const requete =
			this.dialogMode === 'create'
				? this.utilisateursService.enregistrer(payload)
				: this.utilisateursService.modifier(payload);

		requete.subscribe({
			next: (saved) => {
				const id = saved.idUtilisateur || payload.idUtilisateur;
				const roleNom = this.roles.find((r) => r.idRole === this.roleInitial)?.nomRole;
				if (this.dialogMode === 'create' && id && roleNom && roleNom !== 'CLIENT') {
					this.utilisateursService.attribuerRole(id, roleNom).subscribe({
						next: () => this.finEnregistrementOk(),
						error: () => this.finEnregistrementOk('Utilisateur créé, mais le rôle n’a pas pu être attribué.')
					});
					return;
				}
				this.finEnregistrementOk();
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
							? 'Impossible de créer l’utilisateur.'
							: 'Impossible de mettre à jour l’utilisateur.')
				});
			}
		});
	}

	supprimer(item: UtilisateurLigne): void {
		if (!item.idUtilisateur) return;
		this.confirmationService.confirm({
			header: 'Supprimer l’utilisateur',
			message: `Supprimer définitivement ${this.libellePersonne(item)} ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.utilisateursService.supprimer(item.idUtilisateur!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimé',
							detail: 'L’utilisateur a été supprimé.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer l’utilisateur (liens éventuels).'
						});
					}
				});
			}
		});
	}

	libellePersonne(u: {prenom?: string; nom?: string; telephone?: string}): string {
		const nom = [u.prenom, u.nom].filter(Boolean).join(' ').trim();
		return nom || u.telephone || 'Utilisateur';
	}

	libelleStatut(statut?: string): string {
		switch ((statut || '').toUpperCase()) {
			case 'ACTIF':
				return 'Actif';
			case 'INACTIF':
				return 'Inactif';
			default:
				return statut || 'Inconnu';
		}
	}

	classeStatut(statut?: string): string {
		switch ((statut || '').toUpperCase()) {
			case 'ACTIF':
				return 'ok';
			case 'INACTIF':
				return 'ko';
			default:
				return 'muted';
		}
	}

	libelleSexe(sexe?: string): string {
		switch ((sexe || '').toUpperCase()) {
			case 'HOMME':
				return 'Homme';
			case 'FEMME':
				return 'Femme';
			case 'AUTRE':
				return 'Autre';
			default:
				return '-';
		}
	}

	formaterDate(valeur?: string | null): string {
		if (!valeur) return '-';
		const d = this.parseDate(valeur);
		if (!d) return String(valeur);
		return new Intl.DateTimeFormat('fr-FR', {dateStyle: 'medium'}).format(d);
	}

	private finEnregistrementOk(warn?: string): void {
		this.saving = false;
		this.dialogVisible = false;
		if (warn) {
			this.messageService.add({severity: 'warn', summary: 'Partiel', detail: warn});
		} else {
			this.messageService.add({
				severity: 'success',
				summary: 'Succès',
				detail:
					this.dialogMode === 'create'
						? 'Utilisateur créé avec succès.'
						: 'Utilisateur mis à jour avec succès.'
			});
		}
		this.charger();
	}

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.utilisateursFiltres = this.utilisateurs.filter((u) => {
			if (this.filtreStatut && (u.statut || '').toUpperCase() !== this.filtreStatut) return false;
			if (this.filtreRole && !(u.roleIds || []).includes(this.filtreRole)) return false;
			if (!terme) return true;
			const haystack = [
				u.prenom,
				u.nom,
				u.telephone,
				u.courriel,
				u.statut,
				u.rolesLibelle,
				u.sexe
			]
				.filter(Boolean)
				.join(' ')
				.toLowerCase();
			return haystack.includes(terme);
		});
	}

	private mettreAJourKpis(): void {
		const total = this.utilisateurs.length;
		const actifs = this.utilisateurs.filter((u) => (u.statut || '').toUpperCase() === 'ACTIF').length;
		const inactifs = this.utilisateurs.filter((u) => (u.statut || '').toUpperCase() === 'INACTIF').length;
		const avecRole = this.utilisateurs.filter((u) => (u.roleIds || []).length > 0).length;

		this.kpis = [
			{label: 'Total', value: this.formatNumber(total), icon: 'pi pi-users', tone: 'lime'},
			{label: 'Actifs', value: this.formatNumber(actifs), icon: 'pi pi-check-circle', tone: 'teal'},
			{label: 'Inactifs', value: this.formatNumber(inactifs), icon: 'pi pi-times-circle', tone: 'orange'},
			{label: 'Avec rôle', value: this.formatNumber(avecRole), icon: 'pi pi-shield', tone: 'blue'}
		];
	}

	private nouveauFormulaire(): UtilisateurAdmin {
		return {
			nom: '',
			prenom: '',
			telephone: '',
			courriel: '',
			motDePasse: '',
			sexe: undefined,
			statut: 'ACTIF'
		};
	}

	private parseDate(valeur?: string | null): Date | null {
		if (!valeur) return null;
		const s = String(valeur);
		const iso = /^\d{4}-\d{2}-\d{2}/.test(s) ? s.slice(0, 10) : s;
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
