import {Component, HostListener, OnDestroy, OnInit, inject} from '@angular/core';
import {RouterModule} from '@angular/router';
import {LayoutService} from '@/layout/service/layout.service';

@Component({
	selector: 'app-landing',
	standalone: true,
	imports: [RouterModule],
	templateUrl: './landing.html',
	styleUrl: './landing.scss'
})
export class Landing implements OnInit, OnDestroy {
	private readonly layoutService = inject(LayoutService);

	scrolled = false;
	year = new Date().getFullYear();

	avantages = [
		{icon: 'shield', title: 'Produits authentiques', text: 'Qualité garantie'},
		{icon: 'truck', title: 'Livraison rapide', text: 'à domicile ou au bureau'},
		{icon: 'card', title: 'Paiement sécurisé', text: 'Mobile Money & Carte'},
		{icon: 'headset', title: 'Assistance disponible', text: '7j/7'}
	];

	private previousDarkTheme = false;

	ngOnInit(): void {
		this.previousDarkTheme = this.layoutService.isDarkTheme();
		if (this.previousDarkTheme) {
			this.layoutService.layoutConfig.update((state) => ({
				...state,
				darkTheme: false
			}));
		}
		this.onScroll();
	}

	ngOnDestroy(): void {
		this.layoutService.layoutConfig.update((state) => ({
			...state,
			darkTheme: this.previousDarkTheme,
			menuTheme: this.previousDarkTheme ? 'dark' : 'light'
		}));
	}

	@HostListener('window:scroll')
	onScroll(): void {
		this.scrolled = window.scrollY > 12;
	}
}
