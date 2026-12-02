package com.onea.abcash.exception;

import org.springframework.http.HttpStatus;

public class YengaPayException extends RuntimeException {

    private final HttpStatus status;

    public YengaPayException(HttpStatus status, String message) {
        super(message);
        this.status = status;
    }

    public HttpStatus getStatus() {
        return status;
    }
}
