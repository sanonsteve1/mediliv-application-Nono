package com.onea.abcash.controller;

import com.onea.abcash.exception.YengaPayException;
import com.onea.abcash.presentation.dto.YengaPayCheckoutResponse;
import com.onea.abcash.presentation.dto.YengaPayCreateRequest;
import com.onea.abcash.presentation.dto.YengaPayStatusResponse;
import com.onea.abcash.service.YengaPayService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/paiement/yengapay")
public class YengaPayController {

    private final YengaPayService yengaPayService;

    public YengaPayController(YengaPayService yengaPayService) {
        this.yengaPayService = yengaPayService;
    }

    @PostMapping("/creer")
    public YengaPayCheckoutResponse creer(@RequestBody YengaPayCreateRequest request) {
        return yengaPayService.creer(
                request.getIdCommande(),
                request.getModePaiement()
        );
    }

    @GetMapping("/statut/{id}")
    public YengaPayStatusResponse statut(@PathVariable UUID id) {
        return yengaPayService.statut(id);
    }

    @PostMapping("/webhook")
    public YengaPayStatusResponse webhook(
            @RequestHeader(value = "x-webhook-hash", required = false) String hash,
            @RequestBody String body) {
        return yengaPayService.webhook(body, hash);
    }

    @ExceptionHandler(YengaPayException.class)
    public ResponseEntity<Map<String, String>> onYengaPay(YengaPayException ex) {
        return ResponseEntity.status(ex.getStatus()).body(Map.of("error", ex.getMessage()));
    }
}
