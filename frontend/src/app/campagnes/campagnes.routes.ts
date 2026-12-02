import {Routes} from '@angular/router';
import {ResourceListPage} from '@/shared/resource-list/resource-list';

export default [
	{path: '', redirectTo: 'liste', pathMatch: 'full'},
	{
		path: 'liste',
		data: {breadcrumb: 'Campagnes', title: 'Campagnes', source: 'campagnes'},
		component: ResourceListPage
	},
	{
		path: 'offres',
		data: {breadcrumb: 'Offres', title: 'Offres', source: 'offres'},
		component: ResourceListPage
	},
	{
		path: 'coupons',
		data: {breadcrumb: 'Coupons', title: 'Coupons', source: 'coupons'},
		component: ResourceListPage
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
