import {Routes} from '@angular/router';
import {AppLayout} from '@/layout/components/app.layout';
import {authGuard, guestGuard} from '@/guards/auth.guard';

export const appRoutes: Routes = [
	// Page publique : l'ouverture du site affiche l'accueil, pas l'administration.
	{path: '', pathMatch: 'full', redirectTo: 'accueil'},
	{
		path: '',
		component: AppLayout,
		canActivate: [authGuard],
		children: [
			{path: '', redirectTo: '/tableau-de-bord/vue-generale', pathMatch: 'full'},
			{
				path: 'tableau-de-bord',
				data: {breadcrumb: 'Tableau de bord'},
				loadChildren: () => import('@/tableau-de-bord/tableau-de-bord.routes')
			},
			{
				path: 'clients',
				data: {breadcrumb: 'Clients'},
				loadChildren: () => import('@/clients/clients.routes')
			},
			{
				path: 'pharmacies-partenaires',
				data: {breadcrumb: 'Pharmacies partenaires'},
				loadChildren: () => import('@/pharmacies-partenaires/pharmacies-partenaires.routes')
			},
			{
				path: 'catalogue',
				data: {breadcrumb: 'Catalogue des produits'},
				loadChildren: () => import('@/catalogue/catalogue.routes')
			},
			{
				path: 'stocks',
				data: {breadcrumb: 'Gestion des stocks'},
				loadChildren: () => import('@/stocks/stocks.routes')
			},
			{
				path: 'commandes',
				data: {breadcrumb: 'Commandes'},
				loadChildren: () => import('@/commandes/commandes.routes')
			},
			{
				path: 'paiements',
				data: {breadcrumb: 'Paiements'},
				loadChildren: () => import('@/paiements/paiements.routes')
			},
			{
				path: 'livraisons',
				data: {breadcrumb: 'Livraisons'},
				loadChildren: () => import('@/livraisons/livraisons.routes')
			},
			{
				path: 'specialistes',
				data: {breadcrumb: 'Spécialistes'},
				loadChildren: () => import('@/specialistes/specialistes.routes')
			},
			{
				path: 'rendez-vous',
				data: {breadcrumb: 'Rendez-vous'},
				loadChildren: () => import('@/rendez-vous/rendez-vous.routes')
			},
			{
				path: 'etablissements',
				data: {breadcrumb: 'Établissements de santé'},
				loadChildren: () => import('@/etablissements/etablissements.routes')
			},
			{
				path: 'pharmacies-de-garde',
				data: {breadcrumb: 'Pharmacies de garde'},
				loadChildren: () => import('@/pharmacies-de-garde/pharmacies-de-garde.routes')
			},
			{
				path: 'fidelite',
				data: {breadcrumb: 'Programme de fidélité'},
				loadChildren: () => import('@/fidelite/fidelite.routes')
			},
			{
				path: 'recompenses',
				data: {breadcrumb: 'Récompenses'},
				loadChildren: () => import('@/recompenses/recompenses.routes')
			},
			{
				path: 'notifications',
				data: {breadcrumb: 'Notifications'},
				loadChildren: () => import('@/notifications/notifications.routes')
			},
			{
				path: 'campagnes',
				data: {breadcrumb: 'Campagnes promotionnelles'},
				loadChildren: () => import('@/campagnes/campagnes.routes')
			},
			{
				path: 'rapports',
				data: {breadcrumb: 'Rapports et statistiques'},
				loadChildren: () => import('@/rapports/rapports.routes')
			},
			{
				path: 'utilisateurs',
				data: {breadcrumb: 'Utilisateurs et permissions'},
				loadChildren: () => import('@/utilisateurs/utilisateurs.routes')
			},
			{
				path: 'parametres',
				data: {breadcrumb: 'Paramètres'},
				loadChildren: () => import('@/parametres/parametres.routes')
			},
			{
				path: 'journal',
				data: {breadcrumb: 'Journal des activités'},
				loadChildren: () => import('@/journal/journal.routes')
			}
		]
	},
	{
		path: 'accueil',
		loadComponent: () => import('@/pages/landing/landing').then((c) => c.Landing)
	},
	{
		path: 'connexion',
		canActivate: [guestGuard],
		loadComponent: () => import('@/login/login').then((c) => c.Login)
	},
	{
		path: 'notfound',
		loadComponent: () => import('@/pages/notfound/notfound').then((c) => c.Notfound)
	},
	{path: '**', redirectTo: '/notfound'}
];
