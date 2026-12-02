export interface ClientAnnuaire {
	idUtilisateur?: string;
	prenom?: string;
	nom?: string;
	telephone?: string;
	courriel?: string;
}

export interface CommandeClientSource {
	idUtilisateur?: string;
	commentaire?: string | null;
}

export function libellePersonne(personne?: {
	prenom?: string;
	nom?: string;
	telephone?: string;
	courriel?: string;
}): string {
	const nom = [personne?.prenom, personne?.nom].filter((valeur) => !!valeur && valeur.trim()).join(' ').trim();
	return nom || personne?.telephone?.trim() || personne?.courriel?.trim() || '';
}

/** Nom saisi à la commande (JSON dans le commentaire), sinon le compte client. */
export function libelleClientCommande(
	commande: CommandeClientSource | undefined,
	clientMap: Map<string, string>
): string {
	const depuisCommande = libelleClientDepuisCommentaire(commande?.commentaire);
	if (depuisCommande) {
		return depuisCommande;
	}
	const depuisCompte = commande?.idUtilisateur ? clientMap.get(commande.idUtilisateur) : undefined;
	return depuisCompte || '-';
}

export function annuaireClients(clients: ClientAnnuaire[]): Map<string, string> {
	return new Map(
		clients.map((client) => [client.idUtilisateur || '', libellePersonne(client) || 'Client'])
	);
}

function libelleClientDepuisCommentaire(commentaire?: string | null): string | null {
	if (!commentaire) {
		return null;
	}
	const brut = commentaire.trim();
	if (!brut.startsWith('{')) {
		return null;
	}
	try {
		const decoded = JSON.parse(brut) as {client?: {prenom?: string; nom?: string; telephone?: string}};
		const client = decoded?.client;
		if (!client || typeof client !== 'object') {
			return null;
		}
		return libellePersonne(client) || null;
	} catch {
		return null;
	}
}
