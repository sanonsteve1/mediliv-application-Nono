import {Routes} from '@angular/router';
import {ResourceListPage} from '@/shared/resource-list/resource-list';

export default [
	{path: '', redirectTo: 'modeles', pathMatch: 'full'},
	{
		path: 'modeles',
		data: {breadcrumb: 'Modèles', title: 'Notifications', source: 'notifications'},
		component: ResourceListPage
	},
	{
		path: 'envoyees',
		data: {breadcrumb: 'Notifications envoyées', title: 'Notifications envoyées', source: 'notifications-envoyees'},
		component: ResourceListPage
	},
	{
		path: 'preferences',
		data: {breadcrumb: 'Préférences', title: 'Appareils de notification', source: 'preferences-notifications'},
		component: ResourceListPage
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
