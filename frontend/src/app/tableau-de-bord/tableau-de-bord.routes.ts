import {Routes} from '@angular/router';
import {VueGenerale} from '@/tableau-de-bord/vue-generale/vue-generale';
import {Indicateurs} from '@/tableau-de-bord/indicateurs/indicateurs';

export default [
	{path: '', redirectTo: 'vue-generale', pathMatch: 'full'},
	{
		path: 'vue-generale',
		data: {breadcrumb: 'Vue générale', title: 'Vue générale'},
		component: VueGenerale
	},
	{
		path: 'indicateurs',
		data: {breadcrumb: 'Indicateurs', title: 'Indicateurs'},
		component: Indicateurs
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
