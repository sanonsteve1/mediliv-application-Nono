import {Routes} from '@angular/router';
import {ListeClients} from '@/clients/liste/liste-clients';
import {ResourceListPage} from '@/shared/resource-list/resource-list';

export default [
	{path: '', redirectTo: 'liste', pathMatch: 'full'},
	{
		path: 'liste',
		data: {breadcrumb: 'Liste des clients', title: 'Liste des clients'},
		component: ListeClients
	},
	{
		path: 'fiches',
		data: {breadcrumb: 'Fiches clients', title: 'Fiches clients', source: 'clients-fiches'},
		component: ResourceListPage
	},
	{
		path: 'adresses',
		data: {breadcrumb: 'Adresses', title: 'Adresses', source: 'clients-adresses'},
		component: ResourceListPage
	},
	{
		path: 'historique-achats',
		data: {breadcrumb: 'Historique des achats', title: 'Historique des achats', source: 'clients-achats'},
		component: ResourceListPage
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
