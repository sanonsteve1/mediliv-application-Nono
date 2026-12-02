package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.ImageProduitFacade;
import com.onea.abcash.presentation.dto.ImageProduitDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/image-produit")
@SecurityRequirement(name = "Authorization")
public class ImageProduitController {

    private final ImageProduitFacade imageProduitFacade;

    public ImageProduitController(ImageProduitFacade imageProduitFacade) {
        this.imageProduitFacade = imageProduitFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<ImageProduitDto> lister() {
        return imageProduitFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public ImageProduitDto rechercher(@PathVariable UUID id) {
        return imageProduitFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public ImageProduitDto enregistrer(@RequestBody ImageProduitDto dto) {
        return imageProduitFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public ImageProduitDto modifier(@RequestBody ImageProduitDto dto) {
        return imageProduitFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        imageProduitFacade.supprimer(id);
    }
}
