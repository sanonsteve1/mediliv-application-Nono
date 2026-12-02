import {Component, ElementRef, inject, ViewChild} from '@angular/core';
import {CommonModule} from '@angular/common';
import {RouterModule} from '@angular/router';
import {MenuItem} from 'primeng/api';
import {AppMenuitem} from './app.menuitem';

@Component({
	selector: 'app-menu, [app-menu]',
	standalone: true,
	imports: [CommonModule, AppMenuitem, RouterModule],
	template: `
		<ul class="layout-menu" #menuContainer>
			<ng-container *ngFor="let item of model; let i = index">
				<li app-menuitem *ngIf="!item.separator" [item]="item" [index]="i" [root]="true"></li>
				<li *ngIf="item.separator" class="menu-separator"></li>
			</ng-container>
		</ul>`
})
export class AppMenu {
	el: ElementRef = inject(ElementRef);

	@ViewChild('menuContainer') menuContainer!: ElementRef;

	model: MenuItem[] = [
		{
			label: 'Tableau de bord',
			items: [
				{label: 'Vue générale', icon: 'fa fa-tachometer', routerLink: ['/tableau-de-bord/vue-generale']},
				{label: 'Indicateurs', icon: 'fa fa-line-chart', routerLink: ['/tableau-de-bord/indicateurs']}
			]
		},
		{
			label: 'Clients',
			items: [
				{label: 'Liste des clients', icon: 'fa fa-users', routerLink: ['/clients/liste']},
				{label: 'Fiches clients', icon: 'fa fa-id-card', routerLink: ['/clients/fiches']},
				{label: 'Adresses', icon: 'fa fa-map-marker', routerLink: ['/clients/adresses']},
				{label: 'Historique des achats', icon: 'fa fa-shopping-bag', routerLink: ['/clients/historique-achats']}
			]
		},
		{
			label: 'Pharmacies partenaires',
			items: [
				{label: 'Liste des pharmacies', icon: 'fa fa-hospital-o', routerLink: ['/pharmacies-partenaires/liste']},
				{label: 'Points de vente', icon: 'fa fa-map', routerLink: ['/pharmacies-partenaires/points-de-vente']},
				{label: 'Personnel', icon: 'fa fa-user-md', routerLink: ['/pharmacies-partenaires/personnel']},
				{label: 'Validation des partenaires', icon: 'fa fa-check-square-o', routerLink: ['/pharmacies-partenaires/validation']}
			]
		},
		{
			label: 'Catalogue des produits',
			items: [
				{label: 'Produits', icon: 'fa fa-medkit', routerLink: ['/catalogue/produits']},
				{label: 'Catégories', icon: 'fa fa-folder-open', routerLink: ['/catalogue/categories']},
				{label: 'Marques', icon: 'fa fa-tags', routerLink: ['/catalogue/marques']},
				{label: 'Images', icon: 'fa fa-picture-o', routerLink: ['/catalogue/images']},
				{label: 'Promotions', icon: 'fa fa-percent', routerLink: ['/catalogue/promotions']}
			]
		},
		{
			label: 'Gestion des stocks',
			items: [
				{label: 'État des stocks', icon: 'fa fa-cubes', routerLink: ['/stocks/etat']},
				{label: 'Mouvements', icon: 'fa fa-exchange', routerLink: ['/stocks/mouvements']},
				{label: 'Alertes de rupture', icon: 'fa fa-exclamation-triangle', routerLink: ['/stocks/alertes-rupture']},
				{label: 'Inventaires', icon: 'fa fa-clipboard', routerLink: ['/stocks/inventaires']}
			]
		},
		{
			label: 'Commandes',
			items: [
				{label: 'Toutes les commandes', icon: 'fa fa-list', routerLink: ['/commandes/toutes']},
				{label: 'En attente', icon: 'fa fa-clock-o', routerLink: ['/commandes/en-attente']},
				{label: 'Confirmées', icon: 'fa fa-check', routerLink: ['/commandes/confirmees']},
				{label: 'En préparation', icon: 'fa fa-cogs', routerLink: ['/commandes/en-preparation']},
				{label: 'Livrées', icon: 'fa fa-truck', routerLink: ['/commandes/livrees']},
				{label: 'Annulées', icon: 'fa fa-times-circle', routerLink: ['/commandes/annulees']}
			]
		},
		{
			label: 'Paiements',
			items: [
				{label: 'Transactions', icon: 'fa fa-credit-card', routerLink: ['/paiements/transactions']},
				{label: 'Paiements en attente', icon: 'fa fa-hourglass-half', routerLink: ['/paiements/en-attente']},
				{label: 'Échecs', icon: 'fa fa-ban', routerLink: ['/paiements/echecs']},
				{label: 'Remboursements', icon: 'fa fa-undo', routerLink: ['/paiements/remboursements']}
			]
		},
		{
			label: 'Livraisons',
			items: [
				{label: 'Livraisons', icon: 'fa fa-truck', routerLink: ['/livraisons/liste']},
				{label: 'Livreurs', icon: 'fa fa-motorcycle', routerLink: ['/livraisons/livreurs']},
				{label: 'Suivi', icon: 'fa fa-location-arrow', routerLink: ['/livraisons/suivi']},
				{label: 'Zones de livraison', icon: 'fa fa-map-o', routerLink: ['/livraisons/zones']}
			]
		},
		{
			label: 'Spécialistes',
			items: [
				{label: 'Liste des spécialistes', icon: 'fa fa-user-md', routerLink: ['/specialistes/liste']},
				{label: 'Spécialités', icon: 'fa fa-stethoscope', routerLink: ['/specialistes/specialites']},
				{label: 'Disponibilités', icon: 'fa fa-clock-o', routerLink: ['/specialistes/disponibilites']},
				{label: 'Validation des profils', icon: 'fa fa-check-circle', routerLink: ['/specialistes/validation']}
			]
		},
		{
			label: 'Rendez-vous',
			items: [
				{label: 'Tous les rendez-vous', icon: 'fa fa-calendar', routerLink: ['/rendez-vous/tous']},
				{label: 'Demandes en attente', icon: 'fa fa-clock-o', routerLink: ['/rendez-vous/demandes-en-attente']},
				{label: 'Rendez-vous confirmés', icon: 'fa fa-calendar-check-o', routerLink: ['/rendez-vous/confirmes']},
				{label: 'Annulations', icon: 'fa fa-calendar-times-o', routerLink: ['/rendez-vous/annulations']}
			]
		},
		{
			label: 'Établissements de santé',
			items: [
				{label: 'Cliniques', icon: 'fa fa-plus-square', routerLink: ['/etablissements/cliniques']},
				{label: 'Hôpitaux', icon: 'fa fa-hospital-o', routerLink: ['/etablissements/hopitaux']},
				{label: 'Centres médicaux', icon: 'fa fa-building', routerLink: ['/etablissements/centres-medicaux']}
			]
		},
		{
			label: 'Pharmacies de garde',
			items: [
				{label: 'Planning', icon: 'fa fa-calendar', routerLink: ['/pharmacies-de-garde/planning']},
				{label: 'Calendrier des gardes', icon: 'fa fa-calendar-o', routerLink: ['/pharmacies-de-garde/calendrier']},
				{label: 'Validation des gardes', icon: 'fa fa-check-square', routerLink: ['/pharmacies-de-garde/validation']}
			]
		},
		{
			label: 'Programme de fidélité',
			items: [
				{label: 'Vue générale', icon: 'fa fa-star', routerLink: ['/fidelite/vue-generale']},
				{label: 'Membres', icon: 'fa fa-users', routerLink: ['/fidelite/membres']},
				{label: 'Cartes', icon: 'fa fa-id-card-o', routerLink: ['/fidelite/cartes']},
				{label: 'Transactions de points', icon: 'fa fa-exchange', routerLink: ['/fidelite/transactions-points']},
				{label: 'Niveaux', icon: 'fa fa-signal', routerLink: ['/fidelite/niveaux']},
				{label: 'Règles', icon: 'fa fa-sliders', routerLink: ['/fidelite/regles']}
			]
		},
		{
			label: 'Récompenses',
			items: [
				{label: 'Catalogue', icon: 'fa fa-gift', routerLink: ['/recompenses/catalogue']},
				{label: 'Bons de réduction', icon: 'fa fa-ticket', routerLink: ['/recompenses/bons-reduction']},
				{label: 'Échanges', icon: 'fa fa-refresh', routerLink: ['/recompenses/echanges']},
				{label: 'Conditions', icon: 'fa fa-file-text-o', routerLink: ['/recompenses/conditions']}
			]
		},
		{
			label: 'Notifications',
			items: [
				{label: 'Modèles', icon: 'fa fa-file-o', routerLink: ['/notifications/modeles']},
				{label: 'Notifications envoyées', icon: 'fa fa-paper-plane', routerLink: ['/notifications/envoyees']},
				{label: 'Préférences', icon: 'fa fa-cog', routerLink: ['/notifications/preferences']}
			]
		},
		{
			label: 'Campagnes promotionnelles',
			items: [
				{label: 'Campagnes', icon: 'fa fa-bullhorn', routerLink: ['/campagnes/liste']},
				{label: 'Offres', icon: 'fa fa-tag', routerLink: ['/campagnes/offres']},
				{label: 'Coupons', icon: 'fa fa-ticket', routerLink: ['/campagnes/coupons']}
			]
		},
		{
			label: 'Rapports et statistiques',
			items: [
				{label: 'Ventes', icon: 'fa fa-bar-chart', routerLink: ['/rapports/ventes']},
				{label: 'Clients', icon: 'fa fa-pie-chart', routerLink: ['/rapports/clients']},
				{label: 'Produits', icon: 'fa fa-area-chart', routerLink: ['/rapports/produits']},
				{label: 'Commandes', icon: 'fa fa-bar-chart-o', routerLink: ['/rapports/commandes']},
				{label: 'Fidélité', icon: 'fa fa-star-half-o', routerLink: ['/rapports/fidelite']},
				{label: 'Paiements', icon: 'fa fa-money', routerLink: ['/rapports/paiements']}
			]
		},
		{
			label: 'Utilisateurs et permissions',
			items: [
				{label: 'Utilisateurs', icon: 'fa fa-user', routerLink: ['/utilisateurs/liste']},
				{label: 'Rôles', icon: 'fa fa-shield', routerLink: ['/utilisateurs/roles']},
				{label: 'Autorisations', icon: 'fa fa-key', routerLink: ['/utilisateurs/autorisations']}
			]
		},
		{
			label: 'Paramètres',
			items: [
				{label: 'Général', icon: 'fa fa-cog', routerLink: ['/parametres/general']},
				{label: 'Paiements', icon: 'fa fa-credit-card', routerLink: ['/parametres/paiements']},
				{label: 'Livraisons', icon: 'fa fa-truck', routerLink: ['/parametres/livraisons']},
				{label: 'Fidélité', icon: 'fa fa-star', routerLink: ['/parametres/fidelite']},
				{label: 'Notifications', icon: 'fa fa-bell', routerLink: ['/parametres/notifications']}
			]
		},
		{
			label: 'Journal des activités',
			items: [
				{label: 'Connexions', icon: 'fa fa-sign-in', routerLink: ['/journal/connexions']},
				{label: 'Actions administratives', icon: 'fa fa-wrench', routerLink: ['/journal/actions-administratives']},
				{label: 'Modifications', icon: 'fa fa-pencil', routerLink: ['/journal/modifications']}
			]
		}
	];
}
