import {Routes} from '@angular/router';
import {ResourceListPage} from '@/shared/resource-list/resource-list';
import {ListePharmacies} from './liste/liste-pharmacies';

export default [
	{path: '', redirectTo: 'liste', pathMatch: 'full'},
	{
		path: 'liste',
		data: {breadcrumb: 'Liste des pharmacies', title: 'Liste des pharmacies'},
		component: ListePharmacies
	},
	{
		path: 'points-de-vente',
		data: {breadcrumb: 'Points de vente', title: 'Points de vente', source: 'points-de-vente'},
		component: ResourceListPage
	},
	{
		path: 'personnel',
		data: {breadcrumb: 'Personnel', title: 'Personnel', source: 'personnel-pharmacie'},
		component: ResourceListPage
	},
	{
		path: 'validation',
		data: {breadcrumb: 'Validation des partenaires', title: 'Validation des partenaires', source: 'validation-pharmacies'},
		component: ResourceListPage
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
