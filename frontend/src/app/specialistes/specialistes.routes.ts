import {Routes} from '@angular/router';
import {ListeSpecialistes} from './liste/liste-specialistes';
import {ListeSpecialites} from './specialites/liste-specialites';
import {ListeDisponibilites} from './disponibilites/liste-disponibilites';

export default [
	{path: '', redirectTo: 'liste', pathMatch: 'full'},
	{
		path: 'liste',
		data: {
			breadcrumb: 'Liste des spécialistes',
			title: 'Liste des spécialistes',
			mode: 'liste'
		},
		component: ListeSpecialistes
	},
	{
		path: 'specialites',
		data: {breadcrumb: 'Spécialités', title: 'Spécialités'},
		component: ListeSpecialites
	},
	{
		path: 'disponibilites',
		data: {breadcrumb: 'Disponibilités', title: 'Disponibilités'},
		component: ListeDisponibilites
	},
	{
		path: 'validation',
		data: {
			breadcrumb: 'Validation des profils',
			title: 'Validation des profils',
			mode: 'validation'
		},
		component: ListeSpecialistes
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
