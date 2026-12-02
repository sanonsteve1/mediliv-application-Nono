import {CommonModule} from '@angular/common';
import {
	AfterViewInit,
	Component,
	ElementRef,
	NgZone,
	OnDestroy,
	OnInit,
	ViewChild
} from '@angular/core';
import {FormsModule} from '@angular/forms';
import {RouterModule} from '@angular/router';
import L from 'leaflet';
import {Subscription, forkJoin, filter, debounceTime} from 'rxjs';
import {MessageService} from 'primeng/api';
import {ButtonModule} from 'primeng/button';
import {SelectModule} from 'primeng/select';
import {ToastModule} from 'primeng/toast';
import {CommandesService} from '../../../services/commandes.service';
import {Livraison, LivraisonsService} from '../../../services/livraisons.service';
import {RealtimeSyncService} from '../../../services/realtime-sync.service';
import {SuiviLivraison, SuiviLivraisonsService} from '../../../services/suivi-livraisons.service';

interface OptionItem {
	label: string;
	value: string | null;
}

interface PositionLivreur {
	idLivraison: string;
	commandeLibelle: string;
	livreur: string;
	telephone: string;
	statut: string;
	lat: number;
	lng: number;
	destination?: {lat: number; lng: number};
	dateSuivi?: string;
	commentaire?: string;
}

const STATUTS_ACTIFS = new Set([
	'EN_PREPARATION',
	'PRISE_EN_CHARGE',
	'EN_ROUTE',
	'ARRIVE'
]);

@Component({
	selector: 'app-liste-zones',
	standalone: true,
	imports: [CommonModule, FormsModule, RouterModule, ButtonModule, SelectModule, ToastModule],
	providers: [MessageService],
	templateUrl: './liste-zones.html',
	styleUrl: './liste-zones.scss'
})
export class ListeZones implements OnInit, AfterViewInit, OnDestroy {
	@ViewChild('mapHost') mapHost!: ElementRef<HTMLDivElement>;

	loading = true;
	positions: PositionLivreur[] = [];
	filtreLivreur: string | null = null;
	livreurOptions: OptionItem[] = [{label: 'Tous les livreurs actifs', value: null}];
	selectedId: string | null = null;
	lastRefresh: Date | null = null;
	live = true;

	private map?: L.Map;
	private markersLayer?: L.LayerGroup;
	private destinationLayer?: L.LayerGroup;
	private routeLayer?: L.LayerGroup;
	private syncSub?: Subscription;
	private pollTimer?: ReturnType<typeof setInterval>;
	private resizeObserver?: ResizeObserver;
	private initAttempts = 0;
	private viewReady = false;

	constructor(
		private readonly livraisonsService: LivraisonsService,
		private readonly suivisService: SuiviLivraisonsService,
		private readonly commandesService: CommandesService,
		private readonly realtime: RealtimeSyncService,
		private readonly messageService: MessageService,
		private readonly zone: NgZone
	) {}

	ngOnInit(): void {
		this.charger();
		this.syncSub = this.realtime.changements$
			.pipe(
				filter((type) =>
					['ADMIN_SYNC', 'COURIER_TOURS', 'COURIER_POSITION', 'SYNC_ALL'].includes(type)
				),
				debounceTime(400)
			)
			.subscribe(() => {
				if (this.live) this.charger(false);
			});
		this.pollTimer = setInterval(() => {
			if (this.live) this.charger(false);
		}, 20000);
	}

	ngAfterViewInit(): void {
		this.viewReady = true;
		this.initMapWhenReady();
	}

	ngOnDestroy(): void {
		this.syncSub?.unsubscribe();
		if (this.pollTimer) clearInterval(this.pollTimer);
		this.resizeObserver?.disconnect();
		this.resizeObserver = undefined;
		this.map?.remove();
		this.map = undefined;
	}

	get positionsFiltrees(): PositionLivreur[] {
		if (!this.filtreLivreur) return this.positions;
		return this.positions.filter(
			(p) => `${p.livreur}|${p.telephone}` === this.filtreLivreur || p.idLivraison === this.filtreLivreur
		);
	}

	charger(showLoader = true): void {
		if (showLoader) this.loading = true;
		forkJoin({
			livraisons: this.livraisonsService.lister(),
			suivis: this.suivisService.lister(),
			commandes: this.commandesService.lister()
		}).subscribe({
			next: ({livraisons, suivis, commandes}) => {
				const cmdMap = new Map(commandes.map((c) => [c.idCommande || '', c.numeroCommande || 'Commande']));
				const derniersSuivis = this.derniersSuivisParLivraison(suivis);

				this.positions = livraisons
					.filter((l) => STATUTS_ACTIFS.has((l.statutLivraison || '').toUpperCase()))
					.map((l) => this.versPosition(l, derniersSuivis.get(l.idLivraison || ''), cmdMap))
					.filter((p): p is PositionLivreur => !!p)
					.sort((a, b) => (b.dateSuivi || '').localeCompare(a.dateSuivi || ''));

				const opts = new Map<string, string>();
				for (const p of this.positions) {
					const cle = `${p.livreur}|${p.telephone}`;
					if (!opts.has(cle)) opts.set(cle, `${p.livreur} · ${p.telephone}`);
				}
				this.livreurOptions = [
					{label: 'Tous les livreurs actifs', value: null},
					...[...opts.entries()].map(([value, label]) => ({label, value}))
				];

				this.lastRefresh = new Date();
				this.loading = false;
				this.renderMarkers();
			},
			error: () => {
				this.loading = false;
				this.messageService.add({
					severity: 'error',
					summary: 'Erreur',
					detail: 'Impossible de charger les positions des livreurs.'
				});
			}
		});
	}

	onFiltreChange(): void {
		this.renderMarkers();
	}

	centrerSur(position: PositionLivreur): void {
		this.selectedId = position.idLivraison;
		this.map?.setView([position.lat, position.lng], 15, {animate: true});
		this.renderMarkers();
	}

	basculerLive(): void {
		this.live = !this.live;
	}

	formaterDate(valeur?: string | Date | null): string {
		if (!valeur) return '-';
		const date = valeur instanceof Date ? valeur : new Date(valeur);
		if (Number.isNaN(date.getTime())) return String(valeur);
		return new Intl.DateTimeFormat('fr-FR', {dateStyle: 'short', timeStyle: 'medium'}).format(date);
	}

	libelleStatut(statut?: string): string {
		switch ((statut || '').toUpperCase()) {
			case 'EN_PREPARATION':
				return 'En préparation';
			case 'PRISE_EN_CHARGE':
				return 'Prise en charge';
			case 'EN_ROUTE':
				return 'En route';
			case 'ARRIVE':
				return 'Arrivé';
			default:
				return statut || '-';
		}
	}

	private initMapWhenReady(): void {
		const host = this.mapHost?.nativeElement;
		if (!host || this.map) return;

		const ready = host.clientWidth > 0 && host.clientHeight > 0;
		if (!ready && this.initAttempts < 20) {
			this.initAttempts += 1;
			setTimeout(() => this.initMapWhenReady(), 50);
			return;
		}

		this.initMap();
		this.renderMarkers();
	}

	private initMap(): void {
		const host = this.mapHost?.nativeElement;
		if (!host || this.map) return;

		// Conteneur déjà initialisé (HMR) : nettoyer l'id Leaflet.
		if ((host as HTMLElement & {_leaflet_id?: number})._leaflet_id) {
			host.innerHTML = '';
			delete (host as HTMLElement & {_leaflet_id?: number})._leaflet_id;
		}

		const iconRetina = 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon-2x.png';
		const iconUrl = 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon.png';
		const shadowUrl = 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-shadow.png';
		L.Icon.Default.mergeOptions({iconRetinaUrl: iconRetina, iconUrl, shadowUrl});

		this.zone.runOutsideAngular(() => {
			try {
				this.map = L.map(host, {
					center: [12.3714, -1.5197], // Ouagadougou
					zoom: 12,
					zoomControl: true
				});
				L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
					attribution: '&copy; OpenStreetMap',
					maxZoom: 19
				}).addTo(this.map);
				this.markersLayer = L.layerGroup().addTo(this.map);
				this.destinationLayer = L.layerGroup().addTo(this.map);
				this.routeLayer = L.layerGroup().addTo(this.map);

				const refreshSize = () => this.map?.invalidateSize({animate: false});
				requestAnimationFrame(refreshSize);
				setTimeout(refreshSize, 100);
				setTimeout(refreshSize, 400);

				this.resizeObserver?.disconnect();
				this.resizeObserver = new ResizeObserver(() => refreshSize());
				this.resizeObserver.observe(host);
			} catch (err) {
				console.error('[Zones] init carte Leaflet échouée', err);
				this.map = undefined;
			}
		});
	}

	private renderMarkers(): void {
		if (!this.viewReady || !this.map || !this.markersLayer || !this.destinationLayer || !this.routeLayer) {
			return;
		}

		this.markersLayer.clearLayers();
		this.destinationLayer.clearLayers();
		this.routeLayer.clearLayers();

		const points = this.positionsFiltrees;
		const bounds: L.LatLngExpression[] = [];

		for (const p of points) {
			const selected = p.idLivraison === this.selectedId;
			const marker = L.circleMarker([p.lat, p.lng], {
				radius: selected ? 11 : 8,
				color: '#0f4fb8',
				weight: 2,
				fillColor: selected ? '#1b6fe8' : '#7cbf3a',
				fillOpacity: 0.95
			});
			marker.bindPopup(
				`<strong>${this.escape(p.livreur)}</strong><br/>` +
					`${this.escape(p.commandeLibelle)} · ${this.escape(this.libelleStatut(p.statut))}<br/>` +
					`<small>${this.escape(p.telephone)}</small>`
			);
			marker.on('click', () => {
				this.zone.run(() => {
					this.selectedId = p.idLivraison;
				});
			});
			marker.addTo(this.markersLayer);
			bounds.push([p.lat, p.lng]);

			if (p.destination) {
				const dest = L.circleMarker([p.destination.lat, p.destination.lng], {
					radius: 7,
					color: '#b93810',
					weight: 2,
					fillColor: '#f15a24',
					fillOpacity: 0.9
				});
				dest.bindPopup(`Destination · ${this.escape(p.commandeLibelle)}`);
				dest.addTo(this.destinationLayer);
				bounds.push([p.destination.lat, p.destination.lng]);

				L.polyline(
					[
						[p.lat, p.lng],
						[p.destination.lat, p.destination.lng]
					],
					{color: '#1b6fe8', weight: 3, opacity: 0.55, dashArray: '6 6'}
				).addTo(this.routeLayer);
			}
		}

		if (bounds.length === 1) {
			this.map.setView(bounds[0], 14);
		} else if (bounds.length > 1 && !this.selectedId) {
			this.map.fitBounds(L.latLngBounds(bounds), {padding: [40, 40], maxZoom: 15});
		}
		setTimeout(() => this.map?.invalidateSize(), 50);
	}

	private versPosition(
		livraison: Livraison,
		suivi: SuiviLivraison | undefined,
		cmdMap: Map<string, string>
	): PositionLivreur | null {
		const gps =
			this.parserCoordonnees(suivi?.coordonnees) ||
			this.parserCoordonnees(suivi?.commentaire) ||
			this.parserCoordonnees(livraison.coordonneesDestination);
		if (!gps) return null;

		const destination = this.parserCoordonnees(livraison.coordonneesDestination);
		return {
			idLivraison: livraison.idLivraison || '',
			commandeLibelle: cmdMap.get(livraison.idCommande || '') || 'Commande',
			livreur: (livraison.nomLivreur || '').trim() || 'Livreur',
			telephone: (livraison.telephoneLivreur || '').trim() || '-',
			statut: livraison.statutLivraison || '',
			lat: gps.lat,
			lng: gps.lng,
			destination:
				destination && (destination.lat !== gps.lat || destination.lng !== gps.lng)
					? destination
					: undefined,
			dateSuivi: suivi?.dateSuivi || livraison.datePriseEnCharge || livraison.dateCreation,
			commentaire: suivi?.commentaire
		};
	}

	private derniersSuivisParLivraison(suivis: SuiviLivraison[]): Map<string, SuiviLivraison> {
		const map = new Map<string, SuiviLivraison>();
		const tries = [...suivis].sort((a, b) => this.toTime(b.dateSuivi) - this.toTime(a.dateSuivi));
		for (const s of tries) {
			const id = s.idLivraison || '';
			if (!id || map.has(id)) continue;
			map.set(id, s);
		}
		return map;
	}

	/** Accepte `lat,lng`, `POINT(lon lat)`, `SRID=4326;POINT(lon lat)`. */
	private parserCoordonnees(valeur?: string | null): {lat: number; lng: number} | null {
		if (!valeur?.trim()) return null;
		const raw = valeur.trim();

		const point = raw.match(/POINT\s*\(\s*([+-]?\d+(?:\.\d+)?)\s+([+-]?\d+(?:\.\d+)?)\s*\)/i);
		if (point) {
			const lon = Number(point[1]);
			const lat = Number(point[2]);
			if (this.coordsValides(lat, lon)) return {lat, lng: lon};
		}

		const csv = raw.match(/([+-]?\d+(?:\.\d+)?)\s*[,;]\s*([+-]?\d+(?:\.\d+)?)/);
		if (csv) {
			const a = Number(csv[1]);
			const b = Number(csv[2]);
			// Heuristique BF / Afrique de l'Ouest : lat ~ 9-15, lon ~ -6..3
			if (Math.abs(a) <= 90 && Math.abs(b) <= 180) {
				if (Math.abs(a) > 30 && Math.abs(b) <= 30) return {lat: b, lng: a}; // lon,lat inversé
				if (this.coordsValides(a, b)) return {lat: a, lng: b};
			}
		}
		return null;
	}

	private coordsValides(lat: number, lng: number): boolean {
		return Number.isFinite(lat) && Number.isFinite(lng) && Math.abs(lat) <= 90 && Math.abs(lng) <= 180;
	}

	private toTime(valeur?: string): number {
		if (!valeur) return 0;
		const t = new Date(valeur).getTime();
		return Number.isNaN(t) ? 0 : t;
	}

	private escape(value: string): string {
		return value
			.replace(/&/g, '&amp;')
			.replace(/</g, '&lt;')
			.replace(/>/g, '&gt;')
			.replace(/"/g, '&quot;');
	}
}
