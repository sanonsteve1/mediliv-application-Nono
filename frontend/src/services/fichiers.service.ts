import {HttpClient} from '@angular/common/http';
import {Injectable} from '@angular/core';
import {Observable} from 'rxjs';
import {environment} from '@environments/environment';

export interface UploadFichierResponse {
	url: string;
}

@Injectable({
	providedIn: 'root'
})
export class FichiersService {
	constructor(private readonly http: HttpClient) {}

	uploadImage(fichier: File, dossier = 'produits'): Observable<UploadFichierResponse> {
		const formData = new FormData();
		formData.append('fichier', fichier);
		formData.append('dossier', dossier);
		return this.http.post<UploadFichierResponse>('/ws/fichier/upload', formData);
	}

	urlPublique(chemin?: string | null): string {
		if (!chemin?.trim()) {
			return '';
		}
		const valeur = chemin.trim();
		if (
			valeur.startsWith('http://') ||
			valeur.startsWith('https://') ||
			valeur.startsWith('data:') ||
			valeur.startsWith('blob:')
		) {
			return valeur;
		}
		const normalise = valeur.startsWith('/') ? valeur : `/${valeur}`;
		return `${environment.apiUrl}${normalise}`;
	}
}
