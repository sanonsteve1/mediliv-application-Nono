import {Routes} from '@angular/router';
import {ResourceListPage} from '@/shared/resource-list/resource-list';

export default [
	{path: '', redirectTo: 'planning', pathMatch: 'full'},
	{
		path: 'planning',
		data: {breadcrumb: 'Planning', title: 'Planning des gardes', source: 'gardes'},
		component: ResourceListPage
	},
	{
		path: 'calendrier',
		data: {breadcrumb: 'Calendrier des gardes', title: 'Calendrier des gardes', source: 'gardes'},
		component: ResourceListPage
	},
	{
		path: 'validation',
		data: {breadcrumb: 'Validation des gardes', title: 'Validation des gardes', source: 'gardes'},
		component: ResourceListPage
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
