import {Routes} from '@angular/router';
import {ResourceListPage} from '@/shared/resource-list/resource-list';

export default [
	{path: '', redirectTo: 'connexions', pathMatch: 'full'},
	{
		path: 'connexions',
		data: {breadcrumb: 'Connexions', title: 'Connexions', source: 'journal-connexions'},
		component: ResourceListPage
	},
	{
		path: 'actions-administratives',
		data: {breadcrumb: 'Actions administratives', title: 'Actions administratives', source: 'journal-admin'},
		component: ResourceListPage
	},
	{
		path: 'modifications',
		data: {breadcrumb: 'Modifications', title: 'Modifications', source: 'journal'},
		component: ResourceListPage
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
