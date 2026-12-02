import {Routes} from '@angular/router';
import {ListePaiements} from './liste/liste-paiements';

export default [
	{path: '', redirectTo: 'transactions', pathMatch: 'full'},
	{
		path: 'transactions',
		data: {breadcrumb: 'Transactions', title: 'Transactions', mode: 'toutes'},
		component: ListePaiements
	},
	{
		path: 'en-attente',
		data: {breadcrumb: 'Paiements en attente', title: 'Paiements en attente', mode: 'attente'},
		component: ListePaiements
	},
	{
		path: 'echecs',
		data: {breadcrumb: 'Échecs', title: 'Échecs de paiement', mode: 'echecs'},
		component: ListePaiements
	},
	{
		path: 'remboursements',
		data: {breadcrumb: 'Remboursements', title: 'Remboursements', mode: 'remboursements'},
		component: ListePaiements
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
