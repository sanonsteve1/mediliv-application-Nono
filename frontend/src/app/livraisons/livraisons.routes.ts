import {Routes} from '@angular/router';
import {ListeLivraisons} from './liste/liste-livraisons';
import {ListeLivreurs} from './livreurs/liste-livreurs';
import {ListeSuivi} from './suivi/liste-suivi';
import {ListeZones} from './zones/liste-zones';

export default [
	{path: '', redirectTo: 'liste', pathMatch: 'full'},
	{
		path: 'liste',
		data: {breadcrumb: 'Livraisons', title: 'Livraisons'},
		component: ListeLivraisons
	},
	{
		path: 'livreurs',
		data: {breadcrumb: 'Livreurs', title: 'Livreurs'},
		component: ListeLivreurs
	},
	{
		path: 'suivi',
		data: {breadcrumb: 'Suivi', title: 'Suivi des livraisons'},
		component: ListeSuivi
	},
	{
		path: 'zones',
		data: {breadcrumb: 'Zones de livraison', title: 'Zones de livraison'},
		component: ListeZones
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
