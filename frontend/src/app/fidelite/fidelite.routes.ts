import {Routes} from '@angular/router';
import {ResourceListPage} from '@/shared/resource-list/resource-list';

export default [
	{path: '', redirectTo: 'vue-generale', pathMatch: 'full'},
	{
		path: 'vue-generale',
		data: {breadcrumb: 'Vue générale', title: 'Programme de fidélité', source: 'programme-fidelite'},
		component: ResourceListPage
	},
	{
		path: 'membres',
		data: {breadcrumb: 'Membres', title: 'Membres', source: 'membres-fidelite'},
		component: ResourceListPage
	},
	{
		path: 'cartes',
		data: {breadcrumb: 'Cartes', title: 'Cartes', source: 'cartes-fidelite'},
		component: ResourceListPage
	},
	{
		path: 'transactions-points',
		data: {breadcrumb: 'Transactions de points', title: 'Transactions de points', source: 'transactions-fidelite'},
		component: ResourceListPage
	},
	{
		path: 'niveaux',
		data: {breadcrumb: 'Niveaux', title: 'Niveaux', source: 'niveaux-fidelite'},
		component: ResourceListPage
	},
	{
		path: 'regles',
		data: {breadcrumb: 'Règles', title: 'Règles', source: 'regles-fidelite'},
		component: ResourceListPage
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
