import {Component, OnInit} from '@angular/core';
import {AuthService} from "../../../services/auth.service";

@Component({
	selector: 'app-empty',
	standalone: true,
	imports: [],
	providers: [AuthService],
	templateUrl: './nouveau-projet.html'
})
export class NouveauProjet implements OnInit {
	constructor() {
	}

	ngOnInit(): void {
	}
}
