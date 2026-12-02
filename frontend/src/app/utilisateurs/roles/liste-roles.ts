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
import {RoleApp, UtilisateursService} from '../../../services/utilisateurs.service';

interface KpiCard {
	label: string;
	value: string;
	icon: string;
	tone: 'blue' | 'lime' | 'orange' | 'teal';
}

@Component({
	selector: 'app-liste-roles',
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
	templateUrl: './liste-roles.html',
	styleUrl: './liste-roles.scss'
})
export class ListeRoles implements OnInit {
	loading = true;
	saving = false;
	roles: RoleApp[] = [];
	rolesFiltres: RoleApp[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: RoleApp = this.nouveauFormulaire();
	recapVisible = false;
	recap: RoleApp | null = null;

	constructor(
		private readonly utilisateursService: UtilisateursService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		this.charger();
	}

	get dialogTitre(): string {
		return this.dialogMode === 'create' ? 'Nouveau rôle' : 'Fiche rôle';
	}

	charger(): void {
		this.loading = true;
		this.utilisateursService.listerRoles().subscribe({
			next: (roles) => {
				this.roles = roles;
				this.appliquerFiltres();
				this.mettreAJourKpis();
				this.loading = false;
			},
			error: () => {
				this.roles = [];
				this.rolesFiltres = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les rôles.'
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
		this.form = this.nouveauFormulaire();
		this.dialogVisible = true;
	}

	ouvrirDetail(role: RoleApp): void {
		this.dialogMode = 'detail';
		this.form = {...role};
		this.dialogVisible = true;
	}

	ouvrirRecap(role: RoleApp): void {
		this.recap = role;
		this.recapVisible = true;
	}

	fermerRecap(): void {
		this.recapVisible = false;
		this.recap = null;
	}

	modifierDepuisRecap(): void {
		if (!this.recap) return;
		const role = this.recap;
		this.fermerRecap();
		this.ouvrirDetail(role);
	}

	enregistrer(): void {
		if (!this.form.nomRole?.trim()) {
			this.messageService.add({
				severity: 'warn',
				summary: 'Champ requis',
				detail: 'Le nom du rôle est obligatoire.'
			});
			return;
		}

		const payload: RoleApp = {
			idRole: this.form.idRole,
			nomRole: this.form.nomRole.trim().toUpperCase(),
			description: this.form.description?.trim() || undefined
		};

		this.saving = true;
		const requete =
			this.dialogMode === 'create'
				? this.utilisateursService.enregistrerRole(payload)
				: this.utilisateursService.modifierRole(payload);

		requete.subscribe({
			next: () => {
				this.saving = false;
				this.dialogVisible = false;
				this.messageService.add({
					severity: 'success',
					summary: 'Succès',
					detail:
						this.dialogMode === 'create'
							? 'Rôle créé avec succès.'
							: 'Rôle mis à jour avec succès.'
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
							? 'Impossible de créer le rôle.'
							: 'Impossible de mettre à jour le rôle.')
				});
			}
		});
	}

	supprimer(role: RoleApp): void {
		if (!role.idRole) return;
		this.confirmationService.confirm({
			header: 'Supprimer le rôle',
			message: `Supprimer définitivement ${role.nomRole || 'ce rôle'} ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.utilisateursService.supprimerRole(role.idRole!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimé',
							detail: 'Le rôle a été supprimé.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer le rôle (attributions éventuelles).'
						});
					}
				});
			}
		});
	}

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.rolesFiltres = this.roles.filter((r) => {
			if (!terme) return true;
			const haystack = [r.nomRole, r.description].filter(Boolean).join(' ').toLowerCase();
			return haystack.includes(terme);
		});
	}

	private mettreAJourKpis(): void {
		const total = this.roles.length;
		const systeme = this.roles.filter((r) =>
			['ADMIN', 'CLIENT', 'EMPLOYE', 'SPECIALISTE'].includes((r.nomRole || '').toUpperCase())
		).length;

		this.kpis = [
			{label: 'Total rôles', value: this.formatNumber(total), icon: 'pi pi-shield', tone: 'lime'},
			{label: 'Rôles système', value: this.formatNumber(systeme), icon: 'pi pi-lock', tone: 'blue'},
			{
				label: 'Personnalisés',
				value: this.formatNumber(Math.max(0, total - systeme)),
				icon: 'pi pi-pencil',
				tone: 'teal'
			},
			{
				label: 'Dans la liste',
				value: this.formatNumber(this.rolesFiltres.length || total),
				icon: 'pi pi-list',
				tone: 'orange'
			}
		];
	}

	private nouveauFormulaire(): RoleApp {
		return {nomRole: '', description: ''};
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}
}
