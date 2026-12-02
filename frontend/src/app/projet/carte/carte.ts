import {Component, OnInit} from '@angular/core';
import {AuthService} from "../../../services/auth.service";

@Component({
	selector: 'app-empty',
	standalone: true,
	imports: [],
	providers: [AuthService],
	templateUrl: './carte.html'
})
export class Carte implements OnInit {
	constructor() {
	}

	ngOnInit(): void {
	}
}
