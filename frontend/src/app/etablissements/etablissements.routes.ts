import {Routes} from '@angular/router';
import {ListeEtablissements} from './liste/liste-etablissements';

export default [
	{path: '', redirectTo: 'cliniques', pathMatch: 'full'},
	{
		path: 'cliniques',
		data: {
			breadcrumb: 'Cliniques',
			title: 'Cliniques',
			mode: 'cliniques'
		},
		component: ListeEtablissements
	},
	{
		path: 'hopitaux',
		data: {
			breadcrumb: 'Hôpitaux',
			title: 'Hôpitaux',
			mode: 'hopitaux'
		},
		component: ListeEtablissements
	},
	{
		path: 'centres-medicaux',
		data: {
			breadcrumb: 'Centres médicaux',
			title: 'Centres médicaux',
			mode: 'centres-medicaux'
		},
		component: ListeEtablissements
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
