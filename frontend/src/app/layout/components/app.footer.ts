import {Component, inject} from '@angular/core';
import {LayoutService} from "@/layout/service/layout.service";
import {NgClass} from "@angular/common";
import {Image} from "primeng/image";

@Component({
	standalone: true,
	selector: '[app-footer]',
	imports: [NgClass, Image],
	template: `
		<div class="flex justify-start">
			<span class="font-medium text-lg text-muted-color">
				<p-image src="/images/fond_ecran.png" alt="Mediliv" width="32"/>
			</span>
			<span class="titre-logo" [ngClass]="{'text-white': layoutService.isDarkTheme(), 'text-primary': !layoutService.isDarkTheme()}">Mediliv</span>
		</div>
		<div></div>`,
	host: {
		class: 'layout-footer'
	},
	styles: `
		.titre-logo {
			font-family: "Bauhaus 93", serif;
			font-weight: normal;
			font-size: 20px;
		}
	`
})
export class AppFooter {
	layoutService = inject(LayoutService);
}
