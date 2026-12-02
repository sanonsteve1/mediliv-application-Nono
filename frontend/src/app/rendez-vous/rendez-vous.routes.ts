import {Routes} from '@angular/router';
import {ListeRendezVous} from './liste/liste-rendez-vous';

export default [
	{path: '', redirectTo: 'tous', pathMatch: 'full'},
	{
		path: 'tous',
		data: {
			breadcrumb: 'Tous les rendez-vous',
			title: 'Tous les rendez-vous',
			mode: 'tous'
		},
		component: ListeRendezVous
	},
	{
		path: 'demandes-en-attente',
		data: {
			breadcrumb: 'Demandes en attente',
			title: 'Demandes en attente',
			mode: 'attente'
		},
		component: ListeRendezVous
	},
	{
		path: 'confirmes',
		data: {
			breadcrumb: 'Rendez-vous confirmés',
			title: 'Rendez-vous confirmés',
			mode: 'confirmes'
		},
		component: ListeRendezVous
	},
	{
		path: 'annulations',
		data: {
			breadcrumb: 'Annulations',
			title: 'Annulations',
			mode: 'annulations'
		},
		component: ListeRendezVous
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
