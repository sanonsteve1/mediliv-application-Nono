import {Routes} from '@angular/router';
import {ListeStocks} from './etat/liste-stocks';
import {ListeMouvements} from './mouvements/liste-mouvements';

export default [
	{path: '', redirectTo: 'etat', pathMatch: 'full'},
	{
		path: 'etat',
		data: {breadcrumb: 'État des stocks', title: 'État des stocks', mode: 'etat'},
		component: ListeStocks
	},
	{
		path: 'mouvements',
		data: {breadcrumb: 'Mouvements', title: 'Mouvements'},
		component: ListeMouvements
	},
	{
		path: 'alertes-rupture',
		data: {breadcrumb: 'Alertes de rupture', title: 'Alertes de rupture', mode: 'alertes'},
		component: ListeStocks
	},
	{
		path: 'inventaires',
		data: {breadcrumb: 'Inventaires', title: 'Inventaires', mode: 'inventaires'},
		component: ListeStocks
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
