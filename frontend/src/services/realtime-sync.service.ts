import {Injectable, OnDestroy} from '@angular/core';
import {Client, IMessage} from '@stomp/stompjs';
import {Subject} from 'rxjs';
import {AuthService} from './auth.service';
import {environment} from '../../environments/environment';

@Injectable({
	providedIn: 'root'
})
export class RealtimeSyncService implements OnDestroy {
	readonly changements$ = new Subject<string>();
	private client?: Client;

	constructor(private readonly auth: AuthService) {
		this.auth.utilisateurObservable.subscribe((user) => {
			if (user?.id) {
				this.connect();
			} else {
				this.disconnect();
			}
		});
		if (this.auth.isAuthenticated()) {
			this.connect();
		}
	}

	private connect(): void {
		const token = localStorage.getItem('access_token');
		const user = this.auth.getUtilisateurConnecte();
		if (!token || !user?.id) {
			return;
		}
		this.disconnect();
		const wsBase = environment.apiUrl.replace(/^http/, 'ws');
		this.client = new Client({
			brokerURL: `${wsBase}/ws-sync`,
			connectHeaders: {Authorization: `Bearer ${token}`},
			reconnectDelay: 4000,
			heartbeatIncoming: 20000,
			heartbeatOutgoing: 20000,
			onConnect: () => {
				this.client?.subscribe(`/topic/user/${user.id}`, (msg) => this.traiter(msg));
				const roles = this.auth.getFonctionnalites() ?? [];
				if (roles.some((r) => r === 'EMPLOYE' || r === 'ADMIN')) {
					this.client?.subscribe('/topic/employe', (msg) => this.traiter(msg));
				}
				if (roles.includes('ADMIN')) {
					this.client?.subscribe('/topic/admin', (msg) => this.traiter(msg));
				}
			}
		});
		this.client.activate();
	}

	private traiter(msg: IMessage): void {
		try {
			const body = JSON.parse(msg.body);
			this.changements$.next(body.type ?? 'SYNC_ALL');
		} catch {
			this.changements$.next('SYNC_ALL');
		}
	}

	private disconnect(): void {
		this.client?.deactivate();
		this.client = undefined;
	}

	ngOnDestroy(): void {
		this.disconnect();
		this.changements$.complete();
	}
}