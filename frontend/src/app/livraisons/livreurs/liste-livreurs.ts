import {CommonModule} from '@angular/common';
import {Component, OnInit} from '@angular/core';
import {FormsModule} from '@angular/forms';
import {MessageService} from 'primeng/api';
import {ButtonModule} from 'primeng/button';
import {DialogModule} from 'primeng/dialog';
import {IconFieldModule} from 'primeng/iconfield';
import {InputIconModule} from 'primeng/inputicon';
import {InputTextModule} from 'primeng/inputtext';
import {TableModule} from 'primeng/table';
import {ToastModule} from 'primeng/toast';
import {Livraison, LivraisonsService} from '../../../services/livraisons.service';

interface KpiCard {
	label: string;
	value: string;
	icon: string;
	tone: 'blue' | 'lime' | 'orange' | 'teal';
}

interface LivreurLigne {
	cle: string;
	nomLivreur: string;
	telephoneLivreur: string;
	courses: number;
	enCours: number;
	livrees: number;
	echecs: number;
}

@Component({
	selector: 'app-liste-livreurs',
	standalone: true,
	imports: [
		CommonModule,
		FormsModule,
		TableModule,
		ButtonModule,
		InputTextModule,
		IconFieldModule,
		InputIconModule,
		DialogModule,
		ToastModule
	],
	providers: [MessageService],
	templateUrl: './liste-livreurs.html',
	styleUrl: './liste-livreurs.scss'
})
export class ListeLivreurs implements OnInit {
	loading = true;
	livreurs: LivreurLigne[] = [];
	livreursFiltres: LivreurLigne[] = [];
	kpis: KpiCard[] = [];
	recherche = '';
	recapVisible = false;
	recap: LivreurLigne | null = null;

	constructor(
		private readonly livraisonsService: LivraisonsService,
		private readonly messageService: MessageService
	) {}

	ngOnInit(): void {
		this.charger();
	}

	charger(): void {
		this.loading = true;
		this.livraisonsService.lister().subscribe({
			next: (livraisons) => {
				this.livreurs = this.agreger(livraisons);
				this.mettreAJourKpis();
				this.appliquerFiltres();
				this.loading = false;
			},
			error: () => {
				this.livreurs = [];
				this.livreursFiltres = [];
				this.mettreAJourKpis();
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les livreurs.'
				});
			}
		});
	}

	onRechercheChange(): void {
		this.appliquerFiltres();
	}

	reinitialiserFiltres(): void {
		this.recherche = '';
		this.appliquerFiltres();
	}

	ouvrirRecap(livreur: LivreurLigne): void {
		this.recap = livreur;
		this.recapVisible = true;
	}

	fermerRecap(): void {
		this.recapVisible = false;
		this.recap = null;
	}

	private agreger(livraisons: Livraison[]): LivreurLigne[] {
		const map = new Map<string, LivreurLigne>();
		for (const l of livraisons) {
			const nom = (l.nomLivreur || '').trim();
			const tel = (l.telephoneLivreur || '').trim();
			if (!nom && !tel) continue;
			const cle = `${nom.toLowerCase()}|${tel}`;
			let row = map.get(cle);
			if (!row) {
				row = {
					cle,
					nomLivreur: nom || 'Livreur',
					telephoneLivreur: tel || '-',
					courses: 0,
					enCours: 0,
					livrees: 0,
					echecs: 0
				};
				map.set(cle, row);
			}
			row.courses += 1;
			const statut = (l.statutLivraison || '').toUpperCase();
			if (statut === 'LIVREE') row.livrees += 1;
			else if (statut.startsWith('ECHEC')) row.echecs += 1;
			else if (['PRISE_EN_CHARGE', 'EN_ROUTE', 'ARRIVE'].includes(statut)) row.enCours += 1;
		}
		return [...map.values()].sort((a, b) => b.courses - a.courses || a.nomLivreur.localeCompare(b.nomLivreur));
	}

	private appliquerFiltres(): void {
		const terme = this.recherche.trim().toLowerCase();
		this.livreursFiltres = !terme
			? [...this.livreurs]
			: this.livreurs.filter((l) =>
					[l.nomLivreur, l.telephoneLivreur].join(' ').toLowerCase().includes(terme)
				);
	}

	private mettreAJourKpis(): void {
		const total = this.livreurs.length;
		const actifs = this.livreurs.filter((l) => l.enCours > 0).length;
		const courses = this.livreurs.reduce((acc, l) => acc + l.courses, 0);
		const livrees = this.livreurs.reduce((acc, l) => acc + l.livrees, 0);
		this.kpis = [
			{label: 'Livreurs', value: String(total), icon: 'pi pi-users', tone: 'lime'},
			{label: 'En course', value: String(actifs), icon: 'pi pi-truck', tone: 'orange'},
			{label: 'Courses totales', value: String(courses), icon: 'pi pi-list', tone: 'blue'},
			{label: 'Livraisons réussies', value: String(livrees), icon: 'pi pi-check-circle', tone: 'teal'}
		];
	}
}
