package com.onea.abcash.configuration;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.EnableWebMvc;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
@EnableWebMvc
public class WebConfig implements WebMvcConfigurer {

	@Value("${photo.windows_base_path}")
	public String windowsBasePath;

	@Value("${photo.linux_base_path}")
	public String linuxBasePath;

	/**
	 * Origines web autorisées à appeler l'API depuis un navigateur. Les
	 * applications mobiles natives n'envoient pas d'origine et ne sont pas
	 * concernées. Surchargeable par MEDILIV_CORS_ALLOWED_ORIGINS.
	 */
	@Value("${mediliv.cors.allowed-origins}")
	private String[] originesAutorisees;

	@Override
	public void addCorsMappings(CorsRegistry corsRegistry) {
		corsRegistry.addMapping("/**")
				.allowedOriginPatterns(originesAutorisees)
				.allowedMethods("GET", "POST", "PUT", "DELETE", "OPTIONS", "HEAD")
				.maxAge(3600L)
				.allowedHeaders("*")
				.exposedHeaders("Authorization")
				.allowCredentials(true);
	}

	@Override
	public void addResourceHandlers(ResourceHandlerRegistry registry) {
		registry.addResourceHandler("/fichiers/**")
				.addResourceLocations(
						System.getProperty("os.name").startsWith("Windows") ?
								"file:///" + windowsBasePath.replace("\\", "/")+ "/" :
								"file:" + linuxBasePath + "/"
				);
	}
}
