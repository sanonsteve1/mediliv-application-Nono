import {Component, OnInit} from '@angular/core';
import {AuthService} from "../../../services/auth.service";

@Component({
	selector: 'app-empty',
	standalone: true,
	imports: [],
	providers: [AuthService],
	templateUrl: './liste-projet.html'
})
export class ListeProjet implements OnInit {
	constructor() {
	}

	ngOnInit(): void {
	}
}
