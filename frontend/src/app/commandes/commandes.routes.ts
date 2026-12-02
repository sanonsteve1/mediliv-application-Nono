import {Routes} from '@angular/router';
import {ListeCommandes} from './liste/liste-commandes';

export default [
	{path: '', redirectTo: 'toutes', pathMatch: 'full'},
	{
		path: 'toutes',
		data: {breadcrumb: 'Toutes les commandes', title: 'Toutes les commandes', mode: 'toutes'},
		component: ListeCommandes
	},
	{
		path: 'en-attente',
		data: {breadcrumb: 'En attente', title: 'Commandes en attente', mode: 'attente'},
		component: ListeCommandes
	},
	{
		path: 'confirmees',
		data: {breadcrumb: 'Confirmées', title: 'Commandes confirmées', mode: 'confirmees'},
		component: ListeCommandes
	},
	{
		path: 'en-preparation',
		data: {breadcrumb: 'En préparation', title: 'Commandes en préparation', mode: 'preparation'},
		component: ListeCommandes
	},
	{
		path: 'livrees',
		data: {breadcrumb: 'Livrées', title: 'Commandes livrées', mode: 'livrees'},
		component: ListeCommandes
	},
	{
		path: 'annulees',
		data: {breadcrumb: 'Annulées', title: 'Commandes annulées', mode: 'annulees'},
		component: ListeCommandes
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;