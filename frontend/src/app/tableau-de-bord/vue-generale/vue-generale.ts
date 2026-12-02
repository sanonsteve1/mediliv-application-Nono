import {CommonModule} from '@angular/common';
import {Component, OnInit} from '@angular/core';
import {FormsModule} from '@angular/forms';
import {RouterModule} from '@angular/router';
import {ChartModule} from 'primeng/chart';
import {DatePickerModule} from 'primeng/datepicker';
import {
	ApiDate,
	CommandeSummary,
	DashboardService,
	DashboardSnapshot,
	parseApiDate
} from '../../../services/dashboard.service';

interface KpiCard {
	label: string;
	value: string;
	sub: string;
	icon: string;
	tone: 'blue' | 'lime' | 'orange' | 'ink' | 'teal';
}

@Component({
	selector: 'app-vue-generale',
	standalone: true,
	imports: [CommonModule, FormsModule, RouterModule, ChartModule, DatePickerModule],
	templateUrl: './vue-generale.html',
	styleUrl: './vue-generale.scss'
})
export class VueGenerale implements OnInit {
	loading = true;
	kpis: KpiCard[] = [];
	commandesChart: any;
	statutsChart: any = null;
	chartOptions: any;
	doughnutOptions: any;
	plageDates: Date[] | null = null;
	titreEvolution = 'Évolution sur 7 jours';

	private snapshot: DashboardSnapshot | null = null;

	constructor(private readonly dashboardService: DashboardService) {}

	ngOnInit(): void {
		this.initChartOptions();
		this.initPlageParDefaut();
		this.charger();
	}

	charger(): void {
		this.loading = true;
		this.dashboardService.chargerVueGenerale().subscribe({
			next: (data) => {
				this.snapshot = data;
				this.appliquerSnapshot(data);
				this.loading = false;
			},
			error: () => {
				this.snapshot = {
					commandes: [],
					paiements: [],
					livraisons: [],
					pharmacies: [],
					rendezVous: [],
					stocks: [],
					journal: [],
					utilisateurs: []
				};
				this.appliquerSnapshot(this.snapshot);
				this.loading = false;
			}
		});
	}

	onPlageChange(): void {
		if (!this.snapshot) {
			return;
		}
		this.appliquerSnapshot(this.snapshot);
	}

	private initPlageParDefaut(): void {
		const fin = new Date();
		fin.setHours(23, 59, 59, 999);
		const debut = new Date();
		debut.setHours(0, 0, 0, 0);
		debut.setDate(fin.getDate() - 6);
		this.plageDates = [debut, fin];
	}

	private appliquerSnapshot(data: DashboardSnapshot): void {
		const {debut, fin} = this.bornesPlage();

		const commandes = this.filtrerParDate(data.commandes ?? [], (c) => c.dateCommande, debut, fin);
		const paiements = this.filtrerParDate(
			data.paiements ?? [],
			(p) => p.datePaiement || p.dateCreation,
			debut,
			fin
		);
		const livraisons = this.filtrerParDate(data.livraisons ?? [], (l) => l.dateCreation, debut, fin);
		const rendezVous = this.filtrerParDate(data.rendezVous ?? [], (r) => r.dateRendezVous, debut, fin);
		const pharmacies = data.pharmacies ?? [];
		const utilisateurs = data.utilisateurs ?? [];

		const commandesEnAttente = commandes.filter((c) => this.contains(c.statutCommande, 'ATTENTE')).length;
		const ca = commandes.reduce((sum, c) => sum + (c.montantTotal || 0), 0);
		const paiementsEncaisses = paiements.filter(
			(p) =>
				this.contains(p.statut, 'PAYE') ||
				this.contains(p.statut, 'REUSSI') ||
				this.contains(p.statut, 'VALID')
		);
		const montantEncaisse = paiementsEncaisses.reduce((sum, p) => sum + (p.montant || 0), 0);
		const paiementsEnAttente = paiements.filter((p) => this.contains(p.statut, 'ATTENTE')).length;
		const livraisonsEnCours = livraisons.filter((l) => {
			const s = (l.statutLivraison || '').toUpperCase();
			return s && !s.includes('LIVR') && !s.includes('ANNUL');
		}).length;
		const rdvEnAttente = rendezVous.filter((r) => this.contains(r.statut, 'ATTENTE')).length;

		this.kpis = [
			{
				label: 'Commandes',
				value: this.formatNumber(commandes.length),
				sub: `${commandesEnAttente} en attente`,
				icon: 'pi pi-shopping-bag',
				tone: 'blue'
			},
			{
				label: 'Chiffre d’affaires',
				value: `${this.formatMoney(ca)} FCFA`,
				sub: 'Sur toutes les commandes',
				icon: 'pi pi-wallet',
				tone: 'lime'
			},
			{
				label: 'Montant encaissé',
				value: `${this.formatMoney(montantEncaisse)} FCFA`,
				sub: `${paiementsEncaisses.length} paiement(s) payé(s)`,
				icon: 'pi pi-money-bill',
				tone: 'teal'
			},
			{
				label: 'Clients',
				value: this.formatNumber(utilisateurs.length),
				sub: 'Comptes client',
				icon: 'pi pi-users',
				tone: 'ink'
			},
			{
				label: 'Livraisons en cours',
				value: this.formatNumber(livraisonsEnCours),
				sub: `${pharmacies.length} pharmacies`,
				icon: 'pi pi-truck',
				tone: 'orange'
			},
			{
				label: 'RDV en attente',
				value: this.formatNumber(rdvEnAttente),
				sub: `${paiementsEnAttente} paiements en attente`,
				icon: 'pi pi-calendar',
				tone: 'lime'
			}
		];

		this.titreEvolution = this.calculerTitreEvolution(debut, fin);
		this.buildCharts(commandes, debut, fin);
	}

	private filtrerParDate<T>(
		items: T[],
		getDate: (item: T) => ApiDate | undefined,
		debut: Date | null,
		fin: Date | null
	): T[] {
		if (!debut || !fin) {
			return items;
		}
		const start = debut.getTime();
		const end = fin.getTime();
		return items.filter((item) => {
			const time = parseApiDate(getDate(item));
			return time != null && time >= start && time <= end;
		});
	}

	private bornesPlage(): {debut: Date | null; fin: Date | null} {
		if (!this.plageDates || this.plageDates.length === 0 || !this.plageDates[0]) {
			return {debut: null, fin: null};
		}

		const debut = new Date(this.plageDates[0]);
		debut.setHours(0, 0, 0, 0);

		const finSource = this.plageDates[1] || this.plageDates[0];
		const fin = new Date(finSource);
		fin.setHours(23, 59, 59, 999);

		return {debut, fin};
	}

	private calculerTitreEvolution(debut: Date | null, fin: Date | null): string {
		if (!debut || !fin) {
			return 'Évolution';
		}
		const jours = Math.max(1, Math.round((fin.getTime() - debut.getTime()) / 86_400_000) + 1);
		if (jours <= 7 && this.sameCalendarDay(fin, new Date()) && jours === 7) {
			return 'Évolution sur 7 jours';
		}
		return `Évolution du ${debut.toLocaleDateString('fr-FR')} au ${fin.toLocaleDateString('fr-FR')}`;
	}

	private buildCharts(commandes: CommandeSummary[], debut: Date | null, fin: Date | null): void {
		const days = debut && fin ? this.daysBetween(debut, fin) : this.lastDays(7);
		const counts = days.map((day) =>
			commandes.filter((c) => this.sameDay(c.dateCommande, day)).length
		);
		const ca = days.map((day) =>
			commandes
				.filter((c) => this.sameDay(c.dateCommande, day))
				.reduce((sum, c) => sum + (c.montantTotal || 0), 0)
		);

		this.commandesChart = {
			labels: days.map((d) =>
				d.toLocaleDateString('fr-FR', {weekday: 'short', day: '2-digit'})
			),
			datasets: [
				{
					label: 'Commandes',
					data: counts,
					borderColor: '#1b6fe8',
					backgroundColor: 'rgba(27, 111, 232, 0.16)',
					borderWidth: 2,
					fill: true,
					tension: 0.4,
					pointBackgroundColor: '#1b6fe8'
				},
				{
					label: 'CA',
					data: ca,
					borderColor: '#7cbf3a',
					backgroundColor: 'rgba(124, 191, 58, 0.08)',
					borderWidth: 2,
					fill: false,
					tension: 0.4,
					pointBackgroundColor: '#7cbf3a',
					yAxisID: 'y1'
				}
			]
		};

		const groups = new Map<string, number>();
		for (const commande of commandes) {
			const key = commande.statutCommande || 'INCONNU';
			groups.set(key, (groups.get(key) || 0) + 1);
		}
		const labels = [...groups.keys()];
		const values = [...groups.values()];
		const colors = ['#1b6fe8', '#7cbf3a', '#f15a24', '#0f4fb8', '#98a2b3', '#fdb022'];

		this.statutsChart = values.length
			? {
					labels: labels.map((l) => l.replaceAll('_', ' ')),
					datasets: [
						{
							data: values,
							backgroundColor: labels.map((_, i) => colors[i % colors.length]),
							hoverBackgroundColor: labels.map((_, i) => colors[i % colors.length]),
							borderWidth: 0
						}
					]
				}
			: null;
	}

	private initChartOptions(): void {
		const textColor = '#667085';
		const gridColor = 'rgba(16, 24, 40, 0.06)';

		this.chartOptions = {
			maintainAspectRatio: false,
			plugins: {
				legend: {
					labels: {
						color: textColor,
						usePointStyle: true,
						boxWidth: 8
					}
				}
			},
			scales: {
				x: {
					ticks: {color: textColor},
					grid: {color: 'transparent'}
				},
				y: {
					beginAtZero: true,
					ticks: {color: textColor, precision: 0},
					grid: {color: gridColor}
				},
				y1: {
					position: 'right',
					beginAtZero: true,
					ticks: {color: textColor, precision: 0},
					grid: {display: false}
				}
			}
		};

		this.doughnutOptions = {
			maintainAspectRatio: false,
			cutout: '62%',
			layout: {
				padding: {top: 8, bottom: 0, left: 8, right: 8}
			},
			plugins: {
				legend: {
					position: 'bottom',
					labels: {
						color: textColor,
						usePointStyle: true,
						boxWidth: 8,
						padding: 14
					}
				}
			}
		};
	}

	private lastDays(count: number): Date[] {
		const fin = new Date();
		fin.setHours(0, 0, 0, 0);
		const debut = new Date(fin);
		debut.setDate(fin.getDate() - (count - 1));
		return this.daysBetween(debut, fin);
	}

	private daysBetween(debut: Date, fin: Date): Date[] {
		const days: Date[] = [];
		const cursor = new Date(debut);
		cursor.setHours(0, 0, 0, 0);
		const end = new Date(fin);
		end.setHours(0, 0, 0, 0);

		while (cursor.getTime() <= end.getTime()) {
			days.push(new Date(cursor));
			cursor.setDate(cursor.getDate() + 1);
		}

		return days.length ? days : [new Date(debut)];
	}

	private sameDay(value: ApiDate | undefined, day: Date): boolean {
		const time = parseApiDate(value);
		if (time == null) {
			return false;
		}
		return this.sameCalendarDay(new Date(time), day);
	}

	private sameCalendarDay(a: Date, b: Date): boolean {
		return (
			a.getFullYear() === b.getFullYear() &&
			a.getMonth() === b.getMonth() &&
			a.getDate() === b.getDate()
		);
	}

	private contains(value: string | undefined, token: string): boolean {
		return (value || '').toUpperCase().includes(token.toUpperCase());
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}

	private formatMoney(value: number): string {
		return new Intl.NumberFormat('fr-FR', {maximumFractionDigits: 0}).format(value);
	}
}
