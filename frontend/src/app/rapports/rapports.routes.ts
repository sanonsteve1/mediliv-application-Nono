import {Routes} from '@angular/router';
import {RapportPage} from './rapport/rapport-page';

export default [
	{path: '', redirectTo: 'ventes', pathMatch: 'full'},
	{
		path: 'ventes',
		data: {breadcrumb: 'Ventes', title: 'Rapport des ventes', mode: 'ventes'},
		component: RapportPage
	},
	{
		path: 'clients',
		data: {breadcrumb: 'Clients', title: 'Rapport clients', mode: 'clients'},
		component: RapportPage
	},
	{
		path: 'produits',
		data: {breadcrumb: 'Produits', title: 'Rapport produits', mode: 'produits'},
		component: RapportPage
	},
	{
		path: 'commandes',
		data: {breadcrumb: 'Commandes', title: 'Rapport commandes', mode: 'commandes'},
		component: RapportPage
	},
	{
		path: 'fidelite',
		data: {breadcrumb: 'Fidélité', title: 'Rapport fidélité', mode: 'fidelite'},
		component: RapportPage
	},
	{
		path: 'paiements',
		data: {breadcrumb: 'Paiements', title: 'Rapport paiements', mode: 'paiements'},
		component: RapportPage
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
