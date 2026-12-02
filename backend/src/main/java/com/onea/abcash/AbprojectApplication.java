package com.onea.abcash;

import io.swagger.v3.oas.annotations.security.SecurityScheme;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;
import org.springframework.boot.builder.SpringApplicationBuilder;
import org.springframework.boot.web.servlet.support.SpringBootServletInitializer;


import static io.swagger.v3.oas.annotations.enums.SecuritySchemeIn.HEADER;
import static io.swagger.v3.oas.annotations.enums.SecuritySchemeType.APIKEY;

@SpringBootApplication
@EnableScheduling
@SecurityScheme(name = "Authorization", scheme = "basic", type = APIKEY, in = HEADER)
public class AbprojectApplication extends SpringBootServletInitializer {
	public static final Logger log = LoggerFactory.getLogger(AbprojectApplication.class);

	public static void main(String[] args) {

		SpringApplication.run(AbprojectApplication.class, args);
		log.info("""

				================================================================================================
				                                   ABPROJECT started...
				================================================================================================"""
		);
	}

	@Override
	protected SpringApplicationBuilder configure(SpringApplicationBuilder application) {
		return application.sources(AbprojectApplication.class);
	}

}
