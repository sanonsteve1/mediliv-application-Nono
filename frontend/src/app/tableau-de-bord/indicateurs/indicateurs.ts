import {CommonModule} from '@angular/common';
import {Component, OnInit} from '@angular/core';
import {FormsModule} from '@angular/forms';
import {RouterModule} from '@angular/router';
import {ChartModule} from 'primeng/chart';
import {DatePickerModule} from 'primeng/datepicker';
import {TabsModule} from 'primeng/tabs';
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
	icon: string;
	tone: 'blue' | 'lime' | 'orange' | 'ink' | 'teal';
}

interface VolumeIndicateur {
	label: string;
	value: string;
	icon: string;
	tone: 'blue' | 'lime' | 'orange' | 'ink' | 'teal';
}

interface TauxIndicateur {
	label: string;
	valueLabel: string;
	percent: number;
	tone: 'blue' | 'lime' | 'orange' | 'teal';
}

@Component({
	selector: 'app-indicateurs',
	standalone: true,
	imports: [CommonModule, FormsModule, RouterModule, ChartModule, DatePickerModule, TabsModule],
	templateUrl: './indicateurs.html',
	styleUrl: './indicateurs.scss'
})
export class Indicateurs implements OnInit {
	loading = true;
	ongletActif: string | number = 'synthese';
	kpis: KpiCard[] = [];
	volumes: VolumeIndicateur[] = [];
	taux: TauxIndicateur[] = [];
	caChart: any;
	paiementsChart: any = null;
	livraisonsChart: any = null;
	rdvChart: any;
	chartOptions: any;
	rdvOptions: any;
	doughnutOptions: any;
	plageDates: Date[] | null = null;
	titreCa = 'Chiffre d’affaires';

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
		const stocks = data.stocks ?? [];

		const ca = commandes.reduce((sum, c) => sum + (c.montantTotal || 0), 0);
		const panierMoyen = commandes.length ? Math.round(ca / commandes.length) : 0;
		const commandesLivrees = commandes.filter((c) => this.contains(c.statutCommande, 'LIVR')).length;
		const commandesAnnulees = commandes.filter((c) => this.contains(c.statutCommande, 'ANNUL')).length;
		const paiementsReussisListe = paiements.filter(
			(p) => this.contains(p.statut, 'REUSSI') || this.contains(p.statut, 'PAYE') || this.contains(p.statut, 'VALID')
		);
		const paiementsReussis = paiementsReussisListe.length;
		const montantEncaisse = paiementsReussisListe.reduce((sum, p) => sum + (p.montant || 0), 0);
		const paiementsEchec = paiements.filter(
			(p) => this.contains(p.statut, 'ECHEC') || this.contains(p.statut, 'ECHOUE') || this.contains(p.statut, 'ANNUL')
		).length;
		const rdvConfirmes = rendezVous.filter((r) => this.contains(r.statut, 'CONFIRM')).length;
		const alertesStock = stocks.filter((s) => (s.quantiteDisponible ?? 0) <= (s.seuilAlerte ?? 0)).length;
		const pharmaciesActives = (data.pharmacies ?? []).length;

		const tauxLivraison = this.ratio(commandesLivrees, commandes.length);
		const tauxPaiement = this.ratio(paiementsReussis, paiements.length);
		const tauxRdv = this.ratio(rdvConfirmes, rendezVous.length);
		const tauxAnnulation = this.ratio(commandesAnnulees, commandes.length);

		this.kpis = [
			{
				label: 'Chiffre d’affaires',
				value: `${this.formatMoney(ca)} FCFA`,
				icon: 'pi pi-wallet',
				tone: 'lime'
			},
			{
				label: 'Panier moyen',
				value: `${this.formatMoney(panierMoyen)} FCFA`,
				icon: 'pi pi-shopping-cart',
				tone: 'blue'
			},
			{
				label: 'Commandes livrées',
				value: this.formatNumber(commandesLivrees),
				icon: 'pi pi-check-circle',
				tone: 'teal'
			},
			{
				label: 'Montant encaissé',
				value: `${this.formatMoney(montantEncaisse)} FCFA`,
				icon: 'pi pi-money-bill',
				tone: 'teal'
			}
		];

		this.volumes = [
			{
				label: 'Paiements réussis',
				value: this.formatNumber(paiementsReussis),
				icon: 'pi pi-credit-card',
				tone: 'teal'
			},
			{
				label: 'Commandes',
				value: this.formatNumber(commandes.length),
				icon: 'pi pi-shopping-bag',
				tone: 'blue'
			},
			{
				label: 'Livraisons',
				value: this.formatNumber(livraisons.length),
				icon: 'pi pi-truck',
				tone: 'teal'
			},
			{
				label: 'Rendez-vous',
				value: this.formatNumber(rendezVous.length),
				icon: 'pi pi-calendar',
				tone: 'lime'
			},
			{
				label: 'Échecs de paiement',
				value: this.formatNumber(paiementsEchec),
				icon: 'pi pi-ban',
				tone: 'orange'
			},
			{
				label: 'Alertes stock',
				value: this.formatNumber(alertesStock),
				icon: 'pi pi-exclamation-triangle',
				tone: 'ink'
			},
			{
				label: 'Pharmacies',
				value: this.formatNumber(pharmaciesActives),
				icon: 'pi pi-building',
				tone: 'blue'
			}
		];

		this.taux = [
			{
				label: 'Taux de livraison',
				valueLabel: `${tauxLivraison} %`,
				percent: tauxLivraison,
				tone: 'teal'
			},
			{
				label: 'Taux de paiement réussi',
				valueLabel: `${tauxPaiement} %`,
				percent: tauxPaiement,
				tone: 'blue'
			},
			{
				label: 'Taux de RDV confirmés',
				valueLabel: `${tauxRdv} %`,
				percent: tauxRdv,
				tone: 'lime'
			},
			{
				label: 'Taux d’annulation',
				valueLabel: `${tauxAnnulation} %`,
				percent: tauxAnnulation,
				tone: 'orange'
			}
		];

		this.titreCa = this.calculerTitreEvolution(debut, fin);
		this.buildCharts(commandes, paiements, livraisons, rendezVous, debut, fin);
	}

	private buildCharts(
		commandes: CommandeSummary[],
		paiements: DashboardSnapshot['paiements'],
		livraisons: DashboardSnapshot['livraisons'],
		rendezVous: DashboardSnapshot['rendezVous'],
		debut: Date | null,
		fin: Date | null
	): void {
		const days = debut && fin ? this.daysBetween(debut, fin) : this.lastDays(7);

		const commandesParJour = days.map((day) => commandes.filter((c) => this.sameDay(c.dateCommande, day)).length);
		const caParJour = days.map((day) =>
			commandes
				.filter((c) => this.sameDay(c.dateCommande, day))
				.reduce((sum, c) => sum + (c.montantTotal || 0), 0)
		);

		this.caChart = {
			labels: days.map((d) => d.toLocaleDateString('fr-FR', {weekday: 'short', day: '2-digit'})),
			datasets: [
				{
					label: 'Commandes',
					data: commandesParJour,
					borderColor: '#1b6fe8',
					backgroundColor: 'rgba(27, 111, 232, 0.16)',
					borderWidth: 2,
					fill: true,
					tension: 0.4,
					pointBackgroundColor: '#1b6fe8'
				},
				{
					label: 'CA',
					data: caParJour,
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

		this.paiementsChart = this.groupDoughnut(
			paiements.map((p) => p.statut || 'INCONNU'),
			['#1b6fe8', '#7cbf3a', '#f15a24', '#0f4fb8', '#98a2b3', '#fdb022']
		);

		this.livraisonsChart = this.groupDoughnut(
			livraisons.map((l) => l.statutLivraison || 'INCONNU'),
			['#1b6fe8', '#7cbf3a', '#f15a24', '#0f4fb8', '#98a2b3', '#fdb022']
		);

		this.rdvChart = {
			labels: days.map((d) => d.toLocaleDateString('fr-FR', {weekday: 'short', day: '2-digit'})),
			datasets: [
				{
					label: 'Rendez-vous',
					data: days.map((day) => rendezVous.filter((r) => this.sameDay(r.dateRendezVous, day)).length),
					borderColor: '#1b6fe8',
					backgroundColor: 'rgba(27, 111, 232, 0.16)',
					borderWidth: 2,
					fill: true,
					tension: 0.4,
					pointBackgroundColor: '#1b6fe8'
				}
			]
		};
	}

	private groupDoughnut(values: string[], colors: string[]): any | null {
		const groups = new Map<string, number>();
		for (const value of values) {
			groups.set(value, (groups.get(value) || 0) + 1);
		}
		const labels = [...groups.keys()];
		const data = [...groups.values()];
		if (!data.length) {
			return null;
		}
		return {
			labels: labels.map((l) => l.replaceAll('_', ' ')),
			datasets: [
				{
					data,
					backgroundColor: labels.map((_, i) => colors[i % colors.length]),
					hoverBackgroundColor: labels.map((_, i) => colors[i % colors.length]),
					borderWidth: 0
				}
			]
		};
	}

	private initChartOptions(): void {
		const textColor = '#667085';
		const gridColor = 'rgba(16, 24, 40, 0.06)';
		const tickFont = {size: 13};
		const legend = {
			labels: {
				color: textColor,
				usePointStyle: true,
				boxWidth: 8,
				font: {size: 13}
			}
		};

		this.chartOptions = {
			responsive: true,
			maintainAspectRatio: false,
			plugins: {legend},
			scales: {
				x: {
					ticks: {color: textColor, font: tickFont},
					grid: {color: 'transparent'}
				},
				y: {
					beginAtZero: true,
					ticks: {color: textColor, font: tickFont, precision: 0},
					grid: {color: gridColor}
				},
				y1: {
					position: 'right',
					beginAtZero: true,
					ticks: {color: textColor, font: tickFont, precision: 0},
					grid: {display: false}
				}
			}
		};

		this.rdvOptions = {
			responsive: true,
			maintainAspectRatio: false,
			plugins: {legend},
			scales: {
				x: {
					ticks: {color: textColor, font: tickFont},
					grid: {color: 'transparent'}
				},
				y: {
					beginAtZero: true,
					ticks: {color: textColor, font: tickFont, precision: 0},
					grid: {color: gridColor}
				}
			}
		};

		this.doughnutOptions = {
			responsive: true,
			maintainAspectRatio: false,
			cutout: '62%',
			layout: {
				padding: {top: 8, bottom: 0, left: 8, right: 8}
			},
			plugins: {
				legend: {
					position: 'bottom',
					align: 'center',
					labels: {
						color: textColor,
						usePointStyle: true,
						boxWidth: 8,
						padding: 14,
						font: {size: 13}
					}
				}
			}
		};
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
		const today = new Date();
		const sameFin =
			fin.getFullYear() === today.getFullYear() &&
			fin.getMonth() === today.getMonth() &&
			fin.getDate() === today.getDate();
		if (jours === 7 && sameFin) {
			return 'Évolution sur 7 jours';
		}
		return `Évolution du ${debut.toLocaleDateString('fr-FR')} au ${fin.toLocaleDateString('fr-FR')}`;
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
		const date = new Date(time);
		return (
			date.getFullYear() === day.getFullYear() &&
			date.getMonth() === day.getMonth() &&
			date.getDate() === day.getDate()
		);
	}

	private ratio(part: number, total: number): number {
		if (!total) {
			return 0;
		}
		return Math.round((part / total) * 100);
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
