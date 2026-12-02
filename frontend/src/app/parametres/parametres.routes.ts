import {Routes} from '@angular/router';
import {ResourceListPage} from '@/shared/resource-list/resource-list';

export default [
	{path: '', redirectTo: 'general', pathMatch: 'full'},
	{
		path: 'general',
		data: {breadcrumb: 'Général', title: 'Paramètres généraux', source: 'parametres-general'},
		component: ResourceListPage
	},
	{
		path: 'paiements',
		data: {breadcrumb: 'Paiements', title: 'Paramètres paiements', source: 'parametres-paiements'},
		component: ResourceListPage
	},
	{
		path: 'livraisons',
		data: {breadcrumb: 'Livraisons', title: 'Paramètres livraisons', source: 'parametres-livraisons'},
		component: ResourceListPage
	},
	{
		path: 'fidelite',
		data: {breadcrumb: 'Fidélité', title: 'Paramètres fidélité', source: 'parametres-fidelite'},
		component: ResourceListPage
	},
	{
		path: 'notifications',
		data: {breadcrumb: 'Notifications', title: 'Paramètres notifications', source: 'parametres-notifications'},
		component: ResourceListPage
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
