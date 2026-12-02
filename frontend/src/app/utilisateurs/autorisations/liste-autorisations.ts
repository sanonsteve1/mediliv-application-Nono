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
import {InputTextModule} from 'primeng/inputtext';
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

interface AutorisationLigne extends UtilisateurRole {
	utilisateurLibelle?: string;
	roleLibelle?: string;
}

@Component({
	selector: 'app-liste-autorisations',
	standalone: true,
	imports: [
		CommonModule,
		FormsModule,
		TableModule,
		ButtonModule,
		InputTextModule,
		IconFieldModule,
		InputIconModule,
		SelectModule,
		DialogModule,
		ToastModule,
		ConfirmDialogModule
	],
	providers: [MessageService, ConfirmationService],
	templateUrl: './liste-autorisations.html',
	styleUrl: './liste-autorisations.scss'
})
export class ListeAutorisations implements OnInit {
	loading = true;
	saving = false;
	autorisations: AutorisationLigne[] = [];
	autorisationsFiltrees: AutorisationLigne[] = [];
	utilisateurs: UtilisateurAdmin[] = [];
	roles: RoleApp[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	filtreRole: string | null = null;
	dialogVisible = false;
	form: UtilisateurRole = this.nouveauFormulaire();
	utilisateurOptions: OptionItem[] = [];
	roleOptions: OptionItem[] = [{label: 'Tous les rôles', value: null}];
	recapVisible = false;
	recap: AutorisationLigne | null = null;

	constructor(
		private readonly utilisateursService: UtilisateursService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		this.charger();
	}

	get roleFormOptions(): OptionItem[] {
		return this.roleOptions.filter((o) => o.value != null);
	}

	charger(): void {
		this.loading = true;
		forkJoin({
			autorisations: this.utilisateursService.listerAutorisations(),
			utilisateurs: this.utilisateursService.lister(),
			roles: this.utilisateursService.listerRoles()
		}).subscribe({
			next: ({autorisations, utilisateurs, roles}) => {
				this.utilisateurs = utilisateurs;
				this.roles = roles;
				const userMap = new Map(
					utilisateurs.map((u) => [u.idUtilisateur || '', this.libellePersonne(u)])
				);
				const roleMap = new Map(roles.map((r) => [r.idRole || '', r.nomRole || '']));

				this.autorisations = autorisations.map((a) => ({
					...a,
					utilisateurLibelle: userMap.get(a.idUtilisateur || '') || '-',
					roleLibelle: roleMap.get(a.idRole || '') || '-'
				}));

				this.utilisateurOptions = utilisateurs
					.map((u) => ({
						label: this.libellePersonne(u),
						value: u.idUtilisateur || null
					}))
					.filter((o) => !!o.value)
					.sort((a, b) => a.label.localeCompare(b.label, 'fr'));

				this.roleOptions = [
					{label: 'Tous les rôles', value: null},
					...roles
						.map((r) => ({label: r.nomRole || 'Rôle', value: r.idRole || null}))
						.filter((o) => !!o.value)
						.sort((a, b) => a.label.localeCompare(b.label, 'fr'))
				];

				this.appliquerFiltres();
				this.mettreAJourKpis();
				this.loading = false;
			},
			error: () => {
				this.autorisations = [];
				this.autorisationsFiltrees = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les autorisations.'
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
		this.filtreRole = null;
		this.appliquerFiltres();
	}

	ouvrirCreation(): void {
		this.form = this.nouveauFormulaire();
		this.dialogVisible = true;
	}

	ouvrirRecap(item: AutorisationLigne): void {
		this.recap = item;
		this.recapVisible = true;
	}

	fermerRecap(): void {
		this.recapVisible = false;
		this.recap = null;
	}

	enregistrer(): void {
		if (!this.form.idUtilisateur || !this.form.idRole) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champs requis',
				detail: 'Utilisateur et rôle sont obligatoires.'
			});
			return;
		}

		const deja = this.autorisations.some(
			(a) => a.idUtilisateur === this.form.idUtilisateur && a.idRole === this.form.idRole
		);
		if (deja) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Déjà attribué',
				detail: 'Cet utilisateur possède déjà ce rôle.'
			});
			return;
		}

		const payload: UtilisateurRole = {
			idUtilisateur: this.form.idUtilisateur,
			idRole: this.form.idRole,
			dateAttribution: new Date().toISOString()
		};

		this.saving = true;
		this.utilisateursService.enregistrerAutorisation(payload).subscribe({
			next: () => {
				this.saving = false;
				this.dialogVisible = false;
				this.messageService.add({
					severity: 'success',
					summary: 'Succès',
					detail: 'Autorisation attribuée avec succès.'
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
						'Impossible d’attribuer l’autorisation.'
				});
			}
		});
	}

	supprimer(item: AutorisationLigne): void {
		if (!item.idUtilisateur || !item.idRole) return;
		this.confirmationService.confirm({
			header: 'Retirer l’autorisation',
			message: `Retirer le rôle ${item.roleLibelle} de ${item.utilisateurLibelle} ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Retirer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.utilisateursService
					.supprimerAutorisation(item.idUtilisateur!, item.idRole!)
					.subscribe({
						next: () => {
							this.messageService.add({
								severity: 'success',
								summary: 'Retiré',
								detail: 'L’autorisation a été retirée.'
							});
							this.charger();
						},
						error: () => {
							this.messageService.add({
								severity: 'error',
								summary: 'Erreur',
								detail: 'Impossible de retirer l’autorisation.'
							});
						}
					});
			}
		});
	}

	formaterDate(valeur?: string | null): string {
		if (!valeur) return '-';
		const d = new Date(valeur);
		if (Number.isNaN(d.getTime())) return String(valeur);
		return new Intl.DateTimeFormat('fr-FR', {dateStyle: 'medium', timeStyle: 'short'}).format(d);
	}

	private libellePersonne(u: UtilisateurAdmin): string {
		const nom = [u.prenom, u.nom].filter(Boolean).join(' ').trim();
		return nom || u.telephone || u.courriel || 'Utilisateur';
	}

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.autorisationsFiltrees = this.autorisations.filter((a) => {
			if (this.filtreRole && a.idRole !== this.filtreRole) return false;
			if (!terme) return true;
			const haystack = [a.utilisateurLibelle, a.roleLibelle]
				.filter(Boolean)
				.join(' ')
				.toLowerCase();
			return haystack.includes(terme);
		});
	}

	private mettreAJourKpis(): void {
		const total = this.autorisations.length;
		const users = new Set(this.autorisations.map((a) => a.idUtilisateur).filter(Boolean)).size;
		const roles = new Set(this.autorisations.map((a) => a.idRole).filter(Boolean)).size;

		this.kpis = [
			{label: 'Attributions', value: this.formatNumber(total), icon: 'pi pi-key', tone: 'lime'},
			{label: 'Utilisateurs', value: this.formatNumber(users), icon: 'pi pi-users', tone: 'teal'},
			{label: 'Rôles couverts', value: this.formatNumber(roles), icon: 'pi pi-shield', tone: 'blue'},
			{
				label: 'Dans la liste',
				value: this.formatNumber(this.autorisationsFiltrees.length || total),
				icon: 'pi pi-list',
				tone: 'orange'
			}
		];
	}

	private nouveauFormulaire(): UtilisateurRole {
		return {idUtilisateur: undefined, idRole: undefined};
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}
}
