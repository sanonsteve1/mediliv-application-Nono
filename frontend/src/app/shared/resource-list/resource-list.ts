import {CommonModule} from '@angular/common';
import {HttpClient} from '@angular/common/http';
import {Component, OnDestroy, OnInit, inject} from '@angular/core';
import {FormsModule} from '@angular/forms';
import {ActivatedRoute} from '@angular/router';
import {forkJoin, of, Subscription} from 'rxjs';
import {catchError, map} from 'rxjs/operators';
import {IconFieldModule} from 'primeng/iconfield';
import {InputIconModule} from 'primeng/inputicon';
import {InputTextModule} from 'primeng/inputtext';
import {SelectModule} from 'primeng/select';
import {TableModule} from 'primeng/table';
import {
	RESOURCE_SOURCES,
	ResourceFilterDef,
	ResourceKpiDef,
	ResourceLookup,
	ResourceRow,
	ResourceSource
} from './resource-sources';
import {RealtimeSyncService} from '../../../services/realtime-sync.service';

interface KpiCard {
	label: string;
	value: string;
	icon: string;
	tone: ResourceKpiDef['tone'];
}

interface FiltreUi extends ResourceFilterDef {
	selected: string | null;
	options: {label: string; value: string | null}[];
}

@Component({
	selector: 'app-resource-list',
	standalone: true,
	imports: [
		CommonModule,
		FormsModule,
		TableModule,
		InputTextModule,
		IconFieldModule,
		InputIconModule,
		SelectModule
	],
	templateUrl: './resource-list.html',
	styleUrl: './resource-list.scss'
})
export class ResourceListPage implements OnInit, OnDestroy {
	private readonly http = inject(HttpClient);
	private readonly route = inject(ActivatedRoute);
	private readonly realtime = inject(RealtimeSyncService);
	private souscription?: Subscription;
	private souscriptionSync?: Subscription;
	private requete = 0;

	titre = 'Données';
	source: ResourceSource | null = null;
	chargement = true;
	erreur = '';
	recherche = '';
	lignes: ResourceRow[] = [];
	lignesFiltrees: ResourceRow[] = [];
	kpis: KpiCard[] = [];
	filtresUi: FiltreUi[] = [];

	ngOnInit(): void {
		this.souscriptionSync = this.realtime.changements$.subscribe(() => {
			if (!this.chargement) {
				this.charger();
			}
		});
		this.souscription = this.route.data.subscribe((data) => {
			this.titre = (data['title'] as string) || (data['breadcrumb'] as string) || 'Données';
			const cle = data['source'] as string;
			this.source = RESOURCE_SOURCES[cle] ?? null;
			this.recherche = '';
			this.filtresUi = [];
			this.charger();
		});
	}

	ngOnDestroy(): void {
		this.souscription?.unsubscribe();
		this.souscriptionSync?.unsubscribe();
	}

	get rapportPagination(): string {
		const label = this.source?.entityLabel || 'éléments';
		return `Affichage de {first} à {last} sur {totalRecords} ${label}`;
	}

	charger(): void {
		if (!this.source) {
			this.chargement = false;
			this.erreur = 'Cette liste n’est pas configurée.';
			this.lignes = [];
			this.lignesFiltrees = [];
			this.kpis = [];
			return;
		}

		if (!this.source.endpoint) {
			this.chargement = false;
			this.erreur = '';
			this.lignes = [];
			this.kpis = [];
			this.appliquerRecherche();
			return;
		}

		this.chargement = true;
		this.erreur = '';
		const source = this.source;
		const ticket = ++this.requete;
		this.http
			.get<ResourceRow[]>(source.endpoint)
			.pipe(catchError(() => of(null)))
			.subscribe((donnees) => {
				if (ticket !== this.requete) return;
				if (donnees == null) {
					this.chargement = false;
					this.erreur = 'Impossible de charger les données.';
					this.lignes = [];
					this.lignesFiltrees = [];
					this.kpis = [];
					return;
				}
				this.resoudreLibelles(Array.isArray(donnees) ? donnees : [], source, ticket);
			});
	}

	filtrer(): void {
		this.appliquerRecherche();
	}

	reinitialiserFiltres(): void {
		this.recherche = '';
		for (const filtre of this.filtresUi) {
			filtre.selected = null;
		}
		this.appliquerRecherche();
	}

	valeur(ligne: ResourceRow, champ: string, kind?: string): string {
		const brut = ligne[champ];
		if (brut == null || brut === '') return '-';
		if (kind === 'bool') return brut === true || brut === 'true' ? 'Oui' : 'Non';
		if (kind === 'money') {
			const montant = Number(brut);
			if (Number.isNaN(montant)) return String(brut);
			return new Intl.NumberFormat('fr-FR').format(montant) + ' FCFA';
		}
		if (kind === 'date') return this.formaterDate(String(brut));
		if (champ === 'jourSemaine') return this.jour(Number(brut));
		if (typeof brut === 'object') return JSON.stringify(brut);
		const texte = String(brut);
		if ((texte.startsWith('{') || texte.startsWith('[')) && texte.length > 2) {
			try {
				const json = JSON.parse(texte);
				if (Array.isArray(json)) return json.join(' · ');
			} catch {
				return texte;
			}
		}
		return texte;
	}

	classeTag(valeur: string): string {
		const texte = valeur.toUpperCase();
		if (['ACTIF', 'ACTIVE', 'PAYE', 'VALIDE', 'VALIDEE', 'CONFIRMEE', 'CONFIRME', 'LIVREE', 'OUI'].some((mot) => texte.includes(mot))) {
			return 'ok';
		}
		if (['ATTENTE', 'COURS', 'PENDING'].some((mot) => texte.includes(mot))) return 'warn';
		if (['ECHEC', 'ANNUL', 'INACTIF', 'REFUS', 'NON'].some((mot) => texte.includes(mot))) return 'ko';
		return 'info';
	}

	private resoudreLibelles(lignes: ResourceRow[], source: ResourceSource, ticket: number): void {
		const lookups = source.lookups ?? [];
		if (lookups.length === 0) {
			this.publier(lignes, source, ticket);
			return;
		}

		forkJoin(
			lookups.map((lookup) =>
				this.http.get<ResourceRow[]>(lookup.endpoint).pipe(
					map((liste) => ({lookup, liste: Array.isArray(liste) ? liste : []})),
					catchError(() => of({lookup, liste: [] as ResourceRow[]}))
				)
			)
		).subscribe((resultats) => {
			if (ticket !== this.requete) return;
			const enrichies = lignes.map((ligne) => ({...ligne}));
			for (const resultat of resultats) {
				this.appliquerLookup(enrichies, resultat.lookup, resultat.liste);
			}
			this.publier(enrichies, source, ticket);
		});
	}

	private appliquerLookup(lignes: ResourceRow[], lookup: ResourceLookup, referentiel: ResourceRow[]): void {
		const index = new Map<string, string>();
		for (const entree of referentiel) {
			const id = entree[lookup.idField];
			if (id == null) continue;
			const libelle = lookup.labelFields
				.map((champ) => String(entree[champ] ?? '').trim())
				.filter((partie) => partie.length > 0)
				.join(' ');
			index.set(String(id), libelle || '-');
		}
		for (const ligne of lignes) {
			const id = ligne[lookup.field];
			ligne[lookup.as] = id == null ? '-' : index.get(String(id)) ?? '-';
		}
	}

	private publier(lignes: ResourceRow[], source: ResourceSource, ticket: number): void {
		if (ticket !== this.requete) return;
		const preparees = source.prepare ? source.prepare(lignes) : lignes;
		this.lignes = preparees.map((ligne, index) => ({...ligne, _cle: String(index)}));
		this.initialiserFiltres(source);
		this.mettreAJourKpis(source);
		this.chargement = false;
		this.appliquerRecherche();
	}

	private initialiserFiltres(source: ResourceSource): void {
		const defs = source.filters ?? [];
		const selectionPrecedente = new Map(this.filtresUi.map((f) => [f.field, f.selected]));
		this.filtresUi = defs.map((def) => {
			const valeurs = new Set<string>();
			for (const ligne of this.lignes) {
				const brut = ligne[def.field];
				if (brut == null || brut === '') continue;
				valeurs.add(String(brut));
			}
			const options = [
				{label: def.allLabel, value: null as string | null},
				...[...valeurs].sort((a, b) => a.localeCompare(b, 'fr')).map((valeur) => ({
					label: this.libelleOptionFiltre(valeur),
					value: valeur
				}))
			];
			return {
				...def,
				selected: selectionPrecedente.get(def.field) ?? null,
				options
			};
		});
	}

	private mettreAJourKpis(source: ResourceSource): void {
		const defs = source.kpis ?? [];
		this.kpis = defs.map((def) => ({
			label: def.label,
			icon: def.icon,
			tone: def.tone,
			value: this.formatNumber(this.calculerKpi(def))
		}));
	}

	private calculerKpi(def: ResourceKpiDef): number {
		switch (def.kind) {
			case 'count':
				return this.lignes.length;
			case 'equals':
				return this.lignes.filter((ligne) => {
					if (!def.field) return false;
					return String(ligne[def.field] ?? '').toUpperCase() === String(def.value ?? '').toUpperCase();
				}).length;
			case 'truthy':
				return this.lignes.filter((ligne) => {
					if (!def.field) return false;
					const valeur = ligne[def.field];
					return valeur === true || valeur === 'true' || (typeof valeur === 'string' && valeur.trim().length > 0);
				}).length;
			case 'falsy':
				return this.lignes.filter((ligne) => {
					if (!def.field) return false;
					const valeur = ligne[def.field];
					return valeur === false || valeur === 'false' || valeur == null || valeur === '';
				}).length;
			case 'unique': {
				if (!def.field) return 0;
				const set = new Set(
					this.lignes
						.map((ligne) => ligne[def.field!])
						.filter((valeur) => valeur != null && String(valeur).trim() !== '')
						.map((valeur) => String(valeur))
				);
				return set.size;
			}
			default:
				return 0;
		}
	}

	private appliquerRecherche(): void {
		const terme = this.recherche.trim().toLowerCase();
		let resultat = this.lignes;

		for (const filtre of this.filtresUi) {
			if (!filtre.selected) continue;
			resultat = resultat.filter(
				(ligne) => String(ligne[filtre.field] ?? '') === filtre.selected
			);
		}

		if (terme && this.source) {
			const champs = this.source.columns.map((colonne) => colonne.field);
			resultat = resultat.filter((ligne) =>
				champs.some((champ) => String(ligne[champ] ?? '').toLowerCase().includes(terme))
			);
		}

		this.lignesFiltrees = resultat;
	}

	private libelleOptionFiltre(valeur: string): string {
		const normalise = valeur.trim().toLowerCase();
		if (normalise === 'true') return 'Actif';
		if (normalise === 'false') return 'Inactif';
		return valeur.replaceAll('_', ' ');
	}

	private jour(indice: number): string {
		const jours = ['', 'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
		return jours[indice] ?? String(indice);
	}

	private formaterDate(valeur: string): string {
		const numerique = Number(valeur);
		const date =
			Number.isFinite(numerique) && !valeur.includes('-') && !valeur.includes('/')
				? new Date(numerique < 1_000_000_000_000 ? numerique * 1000 : numerique)
				: new Date(valeur);
		if (Number.isNaN(date.getTime())) return valeur;
		const avecHeure = valeur.includes('T') || valeur.includes(':');
		return new Intl.DateTimeFormat('fr-FR', {
			dateStyle: 'short',
			...(avecHeure ? {timeStyle: 'short' as const} : {})
		}).format(date);
	}

	private formatNumber(value: number): string {
		return new Intl.NumberFormat('fr-FR').format(value);
	}
}
