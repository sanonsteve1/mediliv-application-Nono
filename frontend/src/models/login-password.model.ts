export class LoginPassword {
	telephone?: string;
	motDePasse?: string;

	constructor(loginPassword: Partial<LoginPassword>) {
		Object.assign(this, loginPassword);
	}
}
