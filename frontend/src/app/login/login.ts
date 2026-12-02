import {Component, OnInit} from '@angular/core';
import {FormsModule} from '@angular/forms';
import {HttpErrorResponse} from '@angular/common/http';
import {Router} from '@angular/router';
import {AuthService} from '../../services/auth.service';
import {LoginPassword} from '../../models/login-password.model';

@Component({
	selector: 'app-login',
	standalone: true,
	imports: [FormsModule],
	templateUrl: './login.html',
	styleUrl: './login.scss'
})
export class Login implements OnInit {
	private readonly rememberKey = 'mediliv.remember.telephone';

	telephone = '';
	motDePasse = '';
	showPassword = false;
	seSouvenir = false;
	loading = false;
	erreur: string | null = null;

	constructor(
		private readonly authService: AuthService,
		private readonly router: Router
	) {}

	ngOnInit(): void {
		const saved = localStorage.getItem(this.rememberKey);
		if (saved) {
			this.telephone = saved;
			this.seSouvenir = true;
		}
	}

	connecter(): void {
		if (this.loading) {
			return;
		}

		this.erreur = null;
		this.loading = true;

		this.authService
			.authentifier(
				new LoginPassword({
					telephone: this.telephone.trim(),
					motDePasse: this.motDePasse
				})
			)
			.subscribe({
				next: () => {
					this.loading = false;
					if (this.seSouvenir) {
						localStorage.setItem(this.rememberKey, this.telephone.trim());
					} else {
						localStorage.removeItem(this.rememberKey);
					}
					this.router.navigate(['/tableau-de-bord/vue-generale']);
				},
				error: (error: HttpErrorResponse) => {
					this.loading = false;
					this.erreur = this.extraireMessage(error);
				}
			});
	}

	private extraireMessage(error: HttpErrorResponse): string {
		const body = error?.error;
		if (body?.messageAvecCode) {
			return body.messageAvecCode;
		}
		if (body?.message) {
			return body.message;
		}
		if (error.status === 0) {
			return 'Impossible de joindre le serveur. Vérifiez que le backend est démarré.';
		}
		return 'Identifiants incorrects ou connexion impossible.';
	}
}
