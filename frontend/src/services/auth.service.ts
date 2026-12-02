import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {Router} from '@angular/router';
import {JwtHelperService} from '@auth0/angular-jwt';
import {BehaviorSubject, Observable, tap} from 'rxjs';
import {Utilisateur} from '../models/utilisateur.model';
import {LoginPassword} from '../models/login-password.model';
import {Token} from '../models/token.model';

@Injectable({
	providedIn: 'root'
})
export class AuthService {
	private readonly url = '/ws/securite';

	utilisateur = new BehaviorSubject(null as Utilisateur);
	utilisateurObservable = this.utilisateur.asObservable();

	constructor(
		private readonly http: HttpClient,
		private readonly jwtHelper: JwtHelperService,
		private readonly router: Router
	) {}

	static updateAccessToken(token: string): void {
		const raw = token?.startsWith('Bearer ') ? token.substring(7).trim() : token;
		localStorage.removeItem('access_token');
		if (raw) {
			localStorage.setItem('access_token', raw);
		}
	}

	static clearAccessToken(): void {
		localStorage.removeItem('access_token');
	}

	getUtilisateurConnecte(): Utilisateur {
		if (this.isAuthenticated()) {
			return this.decodeToken(this.getToken());
		}
		return null;
	}

	decodeToken(jwt: string): Utilisateur {
		const token = this.jwtHelper.decodeToken(jwt);
		const roles = Array.isArray(token.roles) ? token.roles : token.role ? [token.role] : [];
		return new Utilisateur({
			id: token.id,
			nom: token.nom,
			prenoms: token.prenom ?? token.prenoms,
			login: token.telephone ?? token.username,
			username: token.telephone ?? token.username,
			role: roles[0] ?? null,
			fonctionnalites: token.fonctionnalites ?? roles,
			statut: token.statut
		});
	}

	getRole(): string {
		return this.getUtilisateurConnecte() ? this.getUtilisateurConnecte().role : null;
	}

	getFonctionnalites(): string[] {
		return this.getUtilisateurConnecte() ? this.getUtilisateurConnecte().fonctionnalites : [];
	}

	/**
	 * Authentifie l'utilisateur via téléphone + mot de passe.
	 */
	authentifier(loginPassword: LoginPassword): Observable<Token> {
		return this.http.post<Token>(`${this.url}/auth`, loginPassword).pipe(
			tap((response) => {
				if (response?.token) {
					AuthService.updateAccessToken(response.token);
					this.updateUtilisateurConnecte();
				}
			})
		);
	}

	isAuthenticated(): boolean {
		const token = this.getToken();
		return !!token && !this.jwtHelper.isTokenExpired(token);
	}

	deconnecter(): void {
		AuthService.clearAccessToken();
		this.utilisateur.next(null);
		this.router.navigate(['/connexion']);
	}

	private getToken(): string {
		return localStorage.getItem('access_token') ?? '';
	}

	updateUtilisateurConnecte() {
		this.utilisateur.next(this.getUtilisateurConnecte());
	}

	hasFonctionnalite(codeFonctionnalite: string): boolean {
		return this.getFonctionnalites().includes(codeFonctionnalite);
	}
}
