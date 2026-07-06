package org.pim.cc2526.petpal_api.exceptions;

public class ExpiredException extends RuntimeException {
    public ExpiredException(String message) {
        super(message);
    }
}
