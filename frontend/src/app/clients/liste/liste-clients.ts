import {CommonModule} from '@angular/common';
import {Component, OnInit} from '@angular/core';
import {FormsModule} from '@angular/forms';
import {ConfirmationService, MessageService} from 'primeng/api';
import {ButtonModule} from 'primeng/button';
import {ConfirmDialogModule} from 'primeng/confirmdialog';
import {DatePickerModule} from 'primeng/datepicker';
import {DialogModule} from 'primeng/dialog';
import {IconFieldModule} from 'primeng/iconfield';
import {InputIconModule} from 'primeng/inputicon';
import {InputTextModule} from 'primeng/inputtext';
import {SelectModule} from 'primeng/select';
import {TableModule} from 'primeng/table';
import {ToastModule} from 'primeng/toast';
import {Client, ClientsService} from '../../../services/clients.service';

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
	selector: 'app-liste-clients',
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
		DatePickerModule,
		ToastModule,
		ConfirmDialogModule
	],
	providers: [MessageService, ConfirmationService],
	templateUrl: './liste-clients.html',
	styleUrl: './liste-clients.scss'
})
export class ListeClients implements OnInit {
	loading = true;
	saving = false;
	clients: Client[] = [];
	clientsFiltres: Client[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	filtreStatut: string | null = null;
	filtreSexe: string | null = null;
	dialogVisible = false;
	dialogMode: 'create' | 'detail' = 'create';
	form: Client = this.nouveauFormulaire();
	dateNaissance: Date | null = null;
	recapVisible = false;
	recap: Client | null = null;

	readonly statutOptions: OptionItem[] = [
		{label: 'Tous les statuts', value: null},
		{label: 'Actif', value: 'ACTIF'},
		{label: 'Inactif', value: 'INACTIF'}
	];

	readonly sexeFilterOptions: OptionItem[] = [
		{label: 'Tous', value: null},
		{label: 'Homme', value: 'HOMME'},
		{label: 'Femme', value: 'FEMME'},
		{label: 'Autre', value: 'AUTRE'}
	];

	readonly sexeOptions: OptionItem[] = [
		{label: 'Non renseigné', value: null},
		{label: 'Homme', value: 'HOMME'},
		{label: 'Femme', value: 'FEMME'},
		{label: 'Autre', value: 'AUTRE'}
	];

	constructor(
		private readonly clientsService: ClientsService,
		private readonly messageService: MessageService,
		private readonly confirmationService: ConfirmationService
	) {}

	ngOnInit(): void {
		this.charger();
	}

	charger(): void {
		this.loading = true;
		this.clientsService.lister().subscribe({
			next: (clients) => {
				this.clients = clients;
				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.clients = [];
				this.clientsFiltres = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger la liste des clients.'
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

	onSexeChange(): void {
		this.appliquerFiltres();
	}

	reinitialiserFiltres(): void {
		this.recherche = '';
		this.filtreStatut = null;
		this.filtreSexe = null;
		this.appliquerFiltres();
	}

	ouvrirCreation(): void {
		this.dialogMode = 'create';
		this.form = this.nouveauFormulaire();
		this.dateNaissance = null;
		this.dialogVisible = true;
	}

	ouvrirDetail(client: Client): void {
		this.dialogMode = 'detail';
		this.form = {...client};
		this.dateNaissance = client.dateNaissance ? new Date(client.dateNaissance) : null;
		this.dialogVisible = true;
	}

	ouvrirRecap(client: Client): void {
		this.recap = client;
		this.recapVisible = true;
	}

	fermerRecap(): void {
		this.recapVisible = false;
		this.recap = null;
	}

	modifierDepuisRecap(): void {
		if (!this.recap) return;
		const client = this.recap;
		this.fermerRecap();
		this.ouvrirDetail(client);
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
				detail: 'Le mot de passe est obligatoire pour créer un client.'
			});
			return;
		}

		const payload: Client = {
			...this.form,
			nom: this.form.nom.trim(),
			prenom: this.form.prenom.trim(),
			telephone: this.form.telephone.trim(),
			courriel: this.form.courriel?.trim() || undefined,
			sexe: this.form.sexe || undefined,
			statut: this.form.statut || 'ACTIF',
			dateNaissance: this.dateNaissance
				? this.dateNaissance.toISOString().slice(0, 10)
				: undefined
		};

		this.saving = true;
		const requete =
			this.dialogMode === 'create'
				? this.clientsService.enregistrer(payload)
				: this.clientsService.modifier(payload);

		requete.subscribe({
			next: () => {
				this.saving = false;
				this.dialogVisible = false;
				this.messageService.add({
					severity: 'success',
					summary: 'Succès',
					detail:
						this.dialogMode === 'create'
							? 'Client créé avec succès.'
							: 'Client mis à jour avec succès.'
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
							? 'Impossible de créer le client.'
							: 'Impossible de mettre à jour le client.'
				});
			}
		});
	}

	supprimer(client: Client): void {
		if (!client.idUtilisateur) {
			return;
		}
		this.confirmationService.confirm({
			header: 'Supprimer le client',
			message: `Supprimer définitivement ${this.nomComplet(client)} ?`,
			icon: 'pi pi-trash',
			acceptLabel: 'Supprimer',
			rejectLabel: 'Annuler',
			acceptButtonStyleClass: 'p-button-danger',
			accept: () => {
				this.clientsService.supprimer(client.idUtilisateur!).subscribe({
					next: () => {
						this.messageService.add({
							severity: 'success',
							summary: 'Supprimé',
							detail: 'Le client a été supprimé.'
						});
						this.charger();
					},
					error: () => {
						this.messageService.add({
							severity: 'error',
							summary: 'Erreur',
							detail: 'Impossible de supprimer le client.'
						});
					}
				});
			}
		});
	}

	nomComplet(client: Client): string {
		return `${client.prenom || ''} ${client.nom || ''}`.trim() || 'Client';
	}

	initiales(client: Client): string {
		const prenom = (client.prenom || '').trim();
		const nom = (client.nom || '').trim();
		return `${prenom.charAt(0)}${nom.charAt(0)}`.toUpperCase() || '?';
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

	get dialogTitre(): string {
		return this.dialogMode === 'create' ? 'Nouveau client' : 'Fiche client';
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

	formaterDate(valeur?: string): string {
		if (!valeur) return '-';
		const date = new Date(valeur);
		if (Number.isNaN(date.getTime())) return String(valeur);
		return new Intl.DateTimeFormat('fr-FR', {dateStyle: 'short'}).format(date);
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

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.clientsFiltres = this.clients.filter((client) => {
			const statutOk =
				!this.filtreStatut || (client.statut || '').toUpperCase() === this.filtreStatut;
			const sexeOk = !this.filtreSexe || (client.sexe || '').toUpperCase() === this.filtreSexe;
			if (!statutOk || !sexeOk) {
				return false;
			}
			if (!terme) {
				return true;
			}
			const haystack = [
				client.nom,
				client.prenom,
				client.telephone,
				client.courriel,
				client.sexe,
				client.statut
			]
				.filter(Boolean)
				.join(' ')
				.toLowerCase();
			return haystack.includes(terme);
		});
	}

	private mettreAJourKpis(): void {
		const total = this.clients.length;
		const actifs = this.clients.filter((c) => (c.statut || '').toUpperCase() === 'ACTIF').length;
		const inactifs = this.clients.filter((c) => (c.statut || '').toUpperCase() === 'INACTIF').length;
		const avecCourriel = this.clients.filter((c) => !!c.courriel?.trim()).length;

		this.kpis = [
			{
				label: 'Total clients',
				value: this.formatNumber(total),
				icon: 'pi pi-users',
				tone: 'lime'
			},
			{
				label: 'Clients actifs',
				value: this.formatNumber(actifs),
				icon: 'pi pi-check-circle',
				tone: 'lime'
			},
			{
				label: 'Clients inactifs',
				value: this.formatNumber(inactifs),
				icon: 'pi pi-times-circle',
				tone: 'orange'
			},
			{
				label: 'Avec e-mail',
				value: this.formatNumber(avecCourriel),
				icon: 'pi pi-envelope',
				tone: 'teal'
			}
		];
	}

	private nouveauFormulaire(): Client {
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

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}
}
