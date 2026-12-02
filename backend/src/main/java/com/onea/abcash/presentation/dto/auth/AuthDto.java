package com.onea.abcash.presentation.dto.auth;

public class AuthDto {
	private String telephone;
	private String motDePasse;

	public AuthDto() {
	}

	public AuthDto(String telephone, String motDePasse) {
		this.telephone = telephone;
		this.motDePasse = motDePasse;
	}

	public String getTelephone() {
		return telephone;
	}

	public void setTelephone(String telephone) {
		this.telephone = telephone;
	}

	public String getMotDePasse() {
		return motDePasse;
	}

	public void setMotDePasse(String motDePasse) {
		this.motDePasse = motDePasse;
	}
}
