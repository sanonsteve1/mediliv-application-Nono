import {Routes} from '@angular/router';
import {ListeUtilisateurs} from './liste/liste-utilisateurs';
import {ListeRoles} from './roles/liste-roles';
import {ListeAutorisations} from './autorisations/liste-autorisations';

export default [
	{path: '', redirectTo: 'liste', pathMatch: 'full'},
	{
		path: 'liste',
		data: {breadcrumb: 'Utilisateurs', title: 'Utilisateurs'},
		component: ListeUtilisateurs
	},
	{
		path: 'roles',
		data: {breadcrumb: 'Rôles', title: 'Rôles'},
		component: ListeRoles
	},
	{
		path: 'autorisations',
		data: {breadcrumb: 'Autorisations', title: 'Autorisations'},
		component: ListeAutorisations
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
