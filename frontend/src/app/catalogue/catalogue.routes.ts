import {Routes} from '@angular/router';
import {ResourceListPage} from '@/shared/resource-list/resource-list';
import {ListeCategories} from './categories/liste-categories';
import {ListeImages} from './images/liste-images';
import {ListeMarques} from './marques/liste-marques';
import {ListeProduits} from './produits/liste-produits';

export default [
	{path: '', redirectTo: 'produits', pathMatch: 'full'},
	{
		path: 'produits',
		data: {breadcrumb: 'Produits', title: 'Produits'},
		component: ListeProduits
	},
	{
		path: 'categories',
		data: {breadcrumb: 'Catégories', title: 'Catégories'},
		component: ListeCategories
	},
	{
		path: 'marques',
		data: {breadcrumb: 'Marques', title: 'Marques'},
		component: ListeMarques
	},
	{
		path: 'images',
		data: {breadcrumb: 'Images', title: 'Images'},
		component: ListeImages
	},
	{
		path: 'promotions',
		data: {breadcrumb: 'Promotions', title: 'Promotions', source: 'promotions'},
		component: ResourceListPage
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
