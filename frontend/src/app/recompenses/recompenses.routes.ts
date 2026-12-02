import {Routes} from '@angular/router';
import {ResourceListPage} from '@/shared/resource-list/resource-list';

export default [
	{path: '', redirectTo: 'catalogue', pathMatch: 'full'},
	{
		path: 'catalogue',
		data: {breadcrumb: 'Catalogue', title: 'Catalogue des récompenses', source: 'recompenses'},
		component: ResourceListPage
	},
	{
		path: 'bons-reduction',
		data: {breadcrumb: 'Bons de réduction', title: 'Bons de réduction', source: 'bons-reduction'},
		component: ResourceListPage
	},
	{
		path: 'echanges',
		data: {breadcrumb: 'Échanges', title: 'Échanges', source: 'echanges-recompense'},
		component: ResourceListPage
	},
	{
		path: 'conditions',
		data: {breadcrumb: 'Conditions', title: 'Conditions', source: 'conditions-recompense'},
		component: ResourceListPage
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
