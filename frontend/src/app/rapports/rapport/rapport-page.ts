import {CommonModule} from '@angular/common';
import {Component, OnInit} from '@angular/core';
import {FormsModule} from '@angular/forms';
import {ActivatedRoute} from '@angular/router';
import {ChartModule} from 'primeng/chart';
import {DatePickerModule} from 'primeng/datepicker';
import {IconFieldModule} from 'primeng/iconfield';
import {InputIconModule} from 'primeng/inputicon';
import {InputTextModule} from 'primeng/inputtext';
import {TableModule} from 'primeng/table';
import {parseApiDate} from '../../../services/dashboard.service';
import {RapportSnapshot, RapportsService} from '../../../services/rapports.service';

export type RapportMode =
	| 'ventes'
	| 'clients'
	| 'produits'
	| 'commandes'
	| 'fidelite'
	| 'paiements';

interface KpiCard {
	label: string;
	value: string;
	icon: string;
	tone: 'blue' | 'lime' | 'orange' | 'teal';
}

interface TableColumn {
	field: string;
	header: string;
	kind?: 'text' | 'money' | 'date' | 'tag' | 'number' | 'bool';
}

@Component({
	selector: 'app-rapport-page',
	standalone: true,
	imports: [
		CommonModule,
		FormsModule,
		ChartModule,
		DatePickerModule,
		TableModule,
		InputTextModule,
		IconFieldModule,
		InputIconModule
	],
	templateUrl: './rapport-page.html',
	styleUrl: './rapport-page.scss'
})
export class RapportPage implements OnInit {
	mode: RapportMode = 'ventes';
	loading = true;
	plageDates: Date[] | null = null;
	recherche = '';
	kpis: KpiCard[] = [];
	chartData: any = null;
	chartOptions: any;
	doughnutData: any = null;
	doughnutOptions: any;
	colonnes: TableColumn[] = [];
	lignes: Record<string, unknown>[] = [];
	lignesFiltrees: Record<string, unknown>[] = [];
	chartTitre = 'Évolution';
	repartitionTitre = 'Répartition';

	private snapshot: RapportSnapshot | null = null;

	constructor(
		private readonly route: ActivatedRoute,
		private readonly rapportsService: RapportsService
	) {}

	ngOnInit(): void {
		this.initChartOptions();
		this.initPlageParDefaut();
		this.route.data.subscribe((data) => {
			this.mode = (data['mode'] as RapportMode) || 'ventes';
			if (this.snapshot) {
				this.appliquer();
			} else {
				this.charger();
			}
		});
	}

	get titrePage(): string {
		switch (this.mode) {
			case 'clients':
				return 'Rapport clients';
			case 'produits':
				return 'Rapport produits';
			case 'commandes':
				return 'Rapport commandes';
			case 'fidelite':
				return 'Rapport fidélité';
			case 'paiements':
				return 'Rapport paiements';
			default:
				return 'Rapport des ventes';
		}
	}

	get sousTitrePage(): string {
		switch (this.mode) {
			case 'clients':
				return 'Inscriptions, activité et composition de la base clients.';
			case 'produits':
				return 'Catalogue et volumes associés aux lignes de commande.';
			case 'commandes':
				return 'Volumes, statuts et montants des commandes.';
			case 'fidelite':
				return 'Membres, soldes et utilisation des points.';
			case 'paiements':
				return 'Encaissements, modes et taux de succès.';
			default:
				return 'Chiffre d’affaires et performance commerciale.';
		}
	}

	charger(): void {
		this.loading = true;
		this.rapportsService.charger().subscribe({
			next: (data) => {
				this.snapshot = data;
				this.appliquer();
				this.loading = false;
			},
			error: () => {
				this.snapshot = {
					commandes: [],
					paiements: [],
					clients: [],
					produits: [],
					lignes: [],
					comptesFidelite: []
				};
				this.appliquer();
				this.loading = false;
			}
		});
	}

	onPlageChange(): void {
		this.appliquer();
	}

	onRechercheChange(): void {
		this.filtrerLignes();
	}

	formaterCellule(row: Record<string, unknown>, col: TableColumn): string {
		const valeur = row[col.field];
		if (valeur == null || valeur === '') return '-';
		switch (col.kind) {
			case 'money':
				return this.formatMoney(Number(valeur));
			case 'date':
				return this.formatDate(valeur as string | number);
			case 'number':
				return this.formatNumber(Number(valeur));
			case 'bool':
				return valeur ? 'Oui' : 'Non';
			default:
				return String(valeur);
		}
	}

	classeTag(valeur: unknown): string {
		const s = String(valeur || '').toUpperCase();
		if (/(REUSSI|PAYE|VALID|ACTIF|LIVR|CONFIRM)/.test(s)) return 'ok';
		if (/(ECHEC|ANNUL|INACTIF|REFUS)/.test(s)) return 'ko';
		if (/(ATTENTE|COURS|PREPAR)/.test(s)) return 'warn';
		return 'muted';
	}

	private appliquer(): void {
		if (!this.snapshot) return;
		const {debut, fin} = this.bornesPlage();

		switch (this.mode) {
			case 'clients':
				this.construireClients(debut, fin);
				break;
			case 'produits':
				this.construireProduits(debut, fin);
				break;
			case 'commandes':
				this.construireCommandes(debut, fin);
				break;
			case 'fidelite':
				this.construireFidelite(debut, fin);
				break;
			case 'paiements':
				this.construirePaiements(debut, fin);
				break;
			default:
				this.construireVentes(debut, fin);
		}
		this.filtrerLignes();
	}

	private construireVentes(debut: number | null, fin: number | null): void {
		const commandes = this.filtrerParDate(
			this.snapshot!.commandes,
			(c) => c.dateCommande,
			debut,
			fin
		);
		const ca = commandes.reduce((s, c) => s + (c.montantTotal || 0), 0);
		const livrees = commandes.filter((c) => this.contains(c.statutCommande, 'LIVR')).length;
		const annulees = commandes.filter((c) => this.contains(c.statutCommande, 'ANNUL')).length;
		const panier = commandes.length ? Math.round(ca / commandes.length) : 0;

		this.kpis = [
			{label: 'Chiffre d’affaires', value: `${this.formatMoney(ca)} XOF`, icon: 'pi pi-wallet', tone: 'lime'},
			{label: 'Commandes', value: this.formatNumber(commandes.length), icon: 'pi pi-shopping-cart', tone: 'blue'},
			{label: 'Panier moyen', value: `${this.formatMoney(panier)} XOF`, icon: 'pi pi-chart-line', tone: 'teal'},
			{label: 'Livrées', value: this.formatNumber(livrees), icon: 'pi pi-check-circle', tone: 'orange'}
		];

		this.chartTitre = 'CA par jour';
		this.repartitionTitre = 'Statuts commandes';
		this.chartData = this.serieJournaliere(
			commandes,
			(c) => c.dateCommande,
			(c) => c.montantTotal || 0,
			'CA (XOF)'
		);
		this.doughnutData = this.repartition(commandes.map((c) => c.statutCommande || 'INCONNU'));

		this.colonnes = [
			{field: 'numeroCommande', header: 'N°'},
			{field: 'dateCommande', header: 'Date', kind: 'date'},
			{field: 'modeReception', header: 'Réception', kind: 'tag'},
			{field: 'montantTotal', header: 'Total', kind: 'money'},
			{field: 'statutCommande', header: 'Statut', kind: 'tag'}
		];
		this.lignes = commandes.map((c) => ({...c}));
		void annulees;
	}

	private construireCommandes(debut: number | null, fin: number | null): void {
		const commandes = this.filtrerParDate(
			this.snapshot!.commandes,
			(c) => c.dateCommande,
			debut,
			fin
		);
		const ca = commandes.reduce((s, c) => s + (c.montantTotal || 0), 0);
		const attente = commandes.filter((c) => this.contains(c.statutCommande, 'ATTENTE')).length;
		const confirmees = commandes.filter((c) => this.contains(c.statutCommande, 'CONFIRM')).length;
		const annulees = commandes.filter((c) => this.contains(c.statutCommande, 'ANNUL')).length;

		this.kpis = [
			{label: 'Commandes', value: this.formatNumber(commandes.length), icon: 'pi pi-list', tone: 'lime'},
			{label: 'Montant total', value: `${this.formatMoney(ca)} XOF`, icon: 'pi pi-wallet', tone: 'blue'},
			{label: 'En attente', value: this.formatNumber(attente), icon: 'pi pi-clock', tone: 'orange'},
			{label: 'Confirmées', value: this.formatNumber(confirmees), icon: 'pi pi-check', tone: 'teal'}
		];

		this.chartTitre = 'Commandes par jour';
		this.repartitionTitre = 'Par statut';
		this.chartData = this.serieJournaliere(
			commandes,
			(c) => c.dateCommande,
			() => 1,
			'Commandes'
		);
		this.doughnutData = this.repartition(commandes.map((c) => c.statutCommande || 'INCONNU'));

		this.colonnes = [
			{field: 'numeroCommande', header: 'N°'},
			{field: 'dateCommande', header: 'Date', kind: 'date'},
			{field: 'modeReception', header: 'Réception', kind: 'tag'},
			{field: 'montantTotal', header: 'Total', kind: 'money'},
			{field: 'statutCommande', header: 'Statut', kind: 'tag'}
		];
		this.lignes = commandes.map((c) => ({...c}));
		void annulees;
	}

	private construirePaiements(debut: number | null, fin: number | null): void {
		const paiements = this.filtrerParDate(
			this.snapshot!.paiements,
			(p) => p.datePaiement || p.dateCreation,
			debut,
			fin
		);
		const reussis = paiements.filter(
			(p) =>
				this.contains(p.statut, 'REUSSI') ||
				this.contains(p.statut, 'PAYE') ||
				this.contains(p.statut, 'VALID')
		);
		const echecs = paiements.filter(
			(p) =>
				this.contains(p.statut, 'ECHEC') ||
				this.contains(p.statut, 'ECHOUE') ||
				this.contains(p.statut, 'FAIL')
		);
		const encaisse = reussis.reduce((s, p) => s + (p.montant || 0), 0);
		const taux = paiements.length ? Math.round((reussis.length / paiements.length) * 100) : 0;

		this.kpis = [
			{label: 'Encaissé', value: `${this.formatMoney(encaisse)} XOF`, icon: 'pi pi-money-bill', tone: 'lime'},
			{label: 'Transactions', value: this.formatNumber(paiements.length), icon: 'pi pi-credit-card', tone: 'blue'},
			{label: 'Réussis', value: this.formatNumber(reussis.length), icon: 'pi pi-check-circle', tone: 'teal'},
			{label: 'Taux succès', value: `${taux} %`, icon: 'pi pi-chart-pie', tone: 'orange'}
		];

		this.chartTitre = 'Montants encaissés / jour';
		this.repartitionTitre = 'Par mode';
		this.chartData = this.serieJournaliere(
			reussis,
			(p) => p.datePaiement || p.dateCreation,
			(p) => p.montant || 0,
			'Montant (XOF)'
		);
		this.doughnutData = this.repartition(paiements.map((p) => p.modePaiement || 'INCONNU'));

		this.colonnes = [
			{field: 'referencePaiement', header: 'Référence'},
			{field: 'modePaiement', header: 'Mode', kind: 'tag'},
			{field: 'montant', header: 'Montant', kind: 'money'},
			{field: 'statut', header: 'Statut', kind: 'tag'},
			{field: 'datePaiement', header: 'Date', kind: 'date'}
		];
		this.lignes = paiements.map((p) => ({...p}));
		void echecs;
	}

	private construireClients(debut: number | null, fin: number | null): void {
		const tous = this.snapshot!.clients;
		const periode = this.filtrerParDate(tous, (c) => c.dateCreation, debut, fin);
		const actifs = tous.filter((c) => (c.statut || '').toUpperCase() === 'ACTIF').length;
		const inactifs = tous.filter((c) => (c.statut || '').toUpperCase() === 'INACTIF').length;

		this.kpis = [
			{label: 'Total clients', value: this.formatNumber(tous.length), icon: 'pi pi-users', tone: 'lime'},
			{label: 'Nouveaux (période)', value: this.formatNumber(periode.length), icon: 'pi pi-user-plus', tone: 'blue'},
			{label: 'Actifs', value: this.formatNumber(actifs), icon: 'pi pi-check-circle', tone: 'teal'},
			{label: 'Inactifs', value: this.formatNumber(inactifs), icon: 'pi pi-times-circle', tone: 'orange'}
		];

		this.chartTitre = 'Inscriptions / jour';
		this.repartitionTitre = 'Par statut';
		this.chartData = this.serieJournaliere(periode, (c) => c.dateCreation, () => 1, 'Inscriptions');
		this.doughnutData = this.repartition(tous.map((c) => c.statut || 'INCONNU'));

		this.colonnes = [
			{field: 'prenom', header: 'Prénom'},
			{field: 'nom', header: 'Nom'},
			{field: 'telephone', header: 'Téléphone'},
			{field: 'statut', header: 'Statut', kind: 'tag'},
			{field: 'dateCreation', header: 'Inscrit le', kind: 'date'}
		];
		this.lignes = periode.map((c) => ({...c}));
	}

	private construireProduits(debut: number | null, fin: number | null): void {
		const produits = this.snapshot!.produits;
		const commandesIds = new Set(
			this.filtrerParDate(this.snapshot!.commandes, (c) => c.dateCommande, debut, fin).map(
				(c) => c.idCommande
			)
		);
		const lignes = this.snapshot!.lignes.filter((l) => !l.idCommande || commandesIds.has(l.idCommande));
		const actifs = produits.filter((p) => p.estActif !== false).length;
		const caLignes = lignes.reduce((s, l) => s + (l.montantLigne || 0), 0);
		const qte = lignes.reduce((s, l) => s + (l.quantite || 0), 0);

		const agg = new Map<string, {nom: string; quantite: number; montant: number}>();
		for (const l of lignes) {
			const key = l.idProduit || l.designationProduit || 'inconnu';
			const cur = agg.get(key) || {
				nom: l.designationProduit || produits.find((p) => p.idProduit === l.idProduit)?.nom || 'Produit',
				quantite: 0,
				montant: 0
			};
			cur.quantite += l.quantite || 0;
			cur.montant += l.montantLigne || 0;
			agg.set(key, cur);
		}
		const top = [...agg.values()].sort((a, b) => b.montant - a.montant).slice(0, 10);

		this.kpis = [
			{label: 'Produits catalogue', value: this.formatNumber(produits.length), icon: 'pi pi-box', tone: 'lime'},
			{label: 'Actifs', value: this.formatNumber(actifs), icon: 'pi pi-check-circle', tone: 'teal'},
			{label: 'Qté vendue', value: this.formatNumber(qte), icon: 'pi pi-shopping-bag', tone: 'blue'},
			{label: 'CA lignes', value: `${this.formatMoney(caLignes)} XOF`, icon: 'pi pi-wallet', tone: 'orange'}
		];

		this.chartTitre = 'Top produits (montant)';
		this.repartitionTitre = 'Actifs / inactifs';
		this.chartData = {
			labels: top.map((t) => t.nom),
			datasets: [
				{
					label: 'Montant (XOF)',
					data: top.map((t) => t.montant),
					backgroundColor: 'rgba(124, 191, 58, 0.75)',
					borderRadius: 8
				}
			]
		};
		this.doughnutData = this.repartition(
			produits.map((p) => (p.estActif === false ? 'Inactif' : 'Actif'))
		);

		this.colonnes = [
			{field: 'nom', header: 'Produit'},
			{field: 'quantite', header: 'Quantité', kind: 'number'},
			{field: 'montant', header: 'Montant', kind: 'money'}
		];
		this.lignes = top.map((t) => ({...t}));
	}

	private construireFidelite(debut: number | null, fin: number | null): void {
		const tous = this.snapshot!.comptesFidelite;
		const periode = this.filtrerParDate(tous, (c) => c.dateCreation, debut, fin);
		const solde = tous.reduce((s, c) => s + (c.soldePoints || 0), 0);
		const gagnes = tous.reduce((s, c) => s + (c.totalPointsGagnes || 0), 0);
		const utilises = tous.reduce((s, c) => s + (c.totalPointsUtilises || 0), 0);

		this.kpis = [
			{label: 'Membres', value: this.formatNumber(tous.length), icon: 'pi pi-star', tone: 'lime'},
			{label: 'Nouveaux (période)', value: this.formatNumber(periode.length), icon: 'pi pi-user-plus', tone: 'blue'},
			{label: 'Solde points', value: this.formatNumber(solde), icon: 'pi pi-wallet', tone: 'teal'},
			{label: 'Points utilisés', value: this.formatNumber(utilises), icon: 'pi pi-refresh', tone: 'orange'}
		];

		this.chartTitre = 'Nouveaux membres / jour';
		this.repartitionTitre = 'Points gagnés vs utilisés';
		this.chartData = this.serieJournaliere(periode, (c) => c.dateCreation, () => 1, 'Membres');
		this.doughnutData = {
			labels: ['Gagnés', 'Utilisés', 'Solde'],
			datasets: [
				{
					data: [gagnes, utilises, solde],
					backgroundColor: ['#1b6fe8', '#f15a24', '#7cbf3a'],
					borderWidth: 0
				}
			]
		};

		this.colonnes = [
			{field: 'numeroMembre', header: 'N° membre'},
			{field: 'soldePoints', header: 'Solde', kind: 'number'},
			{field: 'totalPointsGagnes', header: 'Gagnés', kind: 'number'},
			{field: 'totalPointsUtilises', header: 'Utilisés', kind: 'number'},
			{field: 'dateCreation', header: 'Créé le', kind: 'date'}
		];
		this.lignes = (periode.length ? periode : tous).map((c) => ({...c}));
	}

	private filtrerLignes(): void {
		const terme = this.recherche.trim().toLowerCase();
		if (!terme) {
			this.lignesFiltrees = this.lignes;
			return;
		}
		this.lignesFiltrees = this.lignes.filter((row) =>
			Object.values(row)
				.filter((v) => v != null)
				.join(' ')
				.toLowerCase()
				.includes(terme)
		);
	}

	private serieJournaliere<T>(
		items: T[],
		dateFn: (item: T) => string | number | undefined | null,
		valueFn: (item: T) => number,
		label: string
	): any {
		const map = new Map<string, number>();
		for (const item of items) {
			const ms = parseApiDate(dateFn(item) as any);
			if (ms == null) continue;
			const d = new Date(ms);
			const key = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
			map.set(key, (map.get(key) || 0) + valueFn(item));
		}
		const labels = [...map.keys()].sort();
		return {
			labels: labels.map((k) => {
				const [y, m, day] = k.split('-');
				return `${day}/${m}`;
			}),
			datasets: [
				{
					label,
					data: labels.map((k) => map.get(k) || 0),
					fill: true,
					tension: 0.35,
					borderColor: '#1b6fe8',
					backgroundColor: 'rgba(27, 111, 232, 0.12)',
					pointBackgroundColor: '#7cbf3a',
					pointRadius: 3
				}
			]
		};
	}

	private repartition(values: string[]): any {
		const map = new Map<string, number>();
		for (const v of values) {
			const key = (v || 'INCONNU').toUpperCase();
			map.set(key, (map.get(key) || 0) + 1);
		}
		const labels = [...map.keys()];
		const palette = ['#7cbf3a', '#1b6fe8', '#f15a24', '#1db98a', '#667085', '#0f4fb8', '#9a6700'];
		return {
			labels,
			datasets: [
				{
					data: labels.map((k) => map.get(k) || 0),
					backgroundColor: labels.map((_, i) => palette[i % palette.length]),
					borderWidth: 0
				}
			]
		};
	}

	private filtrerParDate<T>(
		items: T[],
		dateFn: (item: T) => string | number | undefined | null,
		debut: number | null,
		fin: number | null
	): T[] {
		if (debut == null && fin == null) return items;
		return items.filter((item) => {
			const ms = parseApiDate(dateFn(item) as any);
			if (ms == null) return false;
			if (debut != null && ms < debut) return false;
			if (fin != null && ms > fin) return false;
			return true;
		});
	}

	private bornesPlage(): {debut: number | null; fin: number | null} {
		const plage = this.plageDates;
		if (!plage?.length) return {debut: null, fin: null};
		const debut = plage[0] ? new Date(plage[0]) : null;
		const fin = plage[1] ? new Date(plage[1]) : plage[0] ? new Date(plage[0]) : null;
		if (debut) debut.setHours(0, 0, 0, 0);
		if (fin) fin.setHours(23, 59, 59, 999);
		return {debut: debut?.getTime() ?? null, fin: fin?.getTime() ?? null};
	}

	private initPlageParDefaut(): void {
		const fin = new Date();
		fin.setHours(23, 59, 59, 999);
		const debut = new Date();
		debut.setHours(0, 0, 0, 0);
		debut.setDate(fin.getDate() - 29);
		this.plageDates = [debut, fin];
	}

	private initChartOptions(): void {
		this.chartOptions = {
			plugins: {legend: {display: false}},
			scales: {
				x: {grid: {display: false}, ticks: {color: '#667085'}},
				y: {grid: {color: '#eef2f6'}, ticks: {color: '#667085'}}
			},
			maintainAspectRatio: false
		};
		this.doughnutOptions = {
			plugins: {legend: {position: 'bottom', labels: {color: '#475467', usePointStyle: true}}},
			maintainAspectRatio: false,
			cutout: '62%'
		};
	}

	private contains(valeur: string | undefined, motif: string): boolean {
		return (valeur || '').toUpperCase().includes(motif.toUpperCase());
	}

	private formatMoney(value: number): string {
		return new Intl.NumberFormat('fr-FR', {maximumFractionDigits: 0}).format(value || 0);
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value || 0);
	}

	private formatDate(valeur: string | number | null | undefined): string {
		const ms = parseApiDate(valeur as any);
		if (ms == null) return '-';
		return new Intl.DateTimeFormat('fr-FR', {dateStyle: 'medium'}).format(new Date(ms));
	}
}
