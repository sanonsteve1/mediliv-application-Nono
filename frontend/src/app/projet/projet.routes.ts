import {Routes} from '@angular/router';
import {ListeProjet} from "@/projet/liste-projet/liste-projet";
import {NouveauProjet} from "@/projet/nouveau-projet/nouveau-projet";
import {Carte} from "@/projet/carte/carte";

export default [
	{path: '', redirectTo: '/projet/liste', pathMatch: 'full'},
	{
		path: 'liste-projet',
		data: {breadcrumb: 'Liste des projets'},
		component: ListeProjet
	},
	{
		path: 'nouveau-projet',
		data: {breadcrumb: 'Nouveau projet'},
		component: NouveauProjet
	},
	{
		path: 'carte-interactive',
		data: {breadcrumb: 'Carte interactive'},
		component: Carte
	},
	{path: '**', redirectTo: '/notfound'}
] as Routes;
