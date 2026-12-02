package com.onea.abcash.controller;

import com.onea.abcash.presentation.dto.MobileAppUpdateDto;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("${api.prefix}/mobile-app")
public class MobileAppUpdateController {

    @Value("${mediliv.mobile.latest-version:1.0.0}")
    private String latestVersion;

    @Value("${mediliv.mobile.min-version:1.0.0}")
    private String minVersion;

    @Value("${mediliv.mobile.store-url:}")
    private String storeUrl;

    @Value("${mediliv.mobile.ota-enabled:true}")
    private boolean otaEnabled;

    @GetMapping("/update")
    public MobileAppUpdateDto updateInfo() {
        MobileAppUpdateDto dto = new MobileAppUpdateDto();
        dto.setVersionDerniere(latestVersion);
        dto.setVersionMinimale(minVersion);
        dto.setUrlMagasin(storeUrl);
        dto.setOtaActive(otaEnabled);
        return dto;
    }
}
