import {Component, OnInit} from '@angular/core';
import {CommitService} from "../../../services/commit.service";
import {Commit} from "../../../models/commit";
import {DatePipe} from "@angular/common";
import {Timeline} from "primeng/timeline";
@Component({
	selector: 'app-empty',
	standalone: true,
	imports: [
		DatePipe,
		Timeline
	],
	templateUrl: './version.html'
})
export class Version implements OnInit {
	private readonly audio = new Audio();
	commits: Commit[] = [];

	constructor(private readonly commitService: CommitService) {
		this.audio.src = 'sons/alerte.mp3';
		this.audio.load();
	}

	ngOnInit(): void {
		// this.jouerSon();
		this.getCommits();
	}

	jouerSon() {
		console.log(this.audio);
		this.audio.play().catch((error) => {
			console.error('Erreur lors de la lecture du son :', error);
		});
	}

	getCommits(): void {
		this.commitService.getCommits().subscribe(data => {
			this.commits = data;
		});
	}
}
