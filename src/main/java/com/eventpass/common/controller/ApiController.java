package com.eventpass.common.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

/**
 * Raíz del microservicio: índice de sus endpoints (GET /).
 * Sirve para comprobar rápido en el navegador qué contenedor responde.
 */
@RestController
public class ApiController {

    private record Ruta(String metodo, String path, String descripcion) {
    }

    private static final List<Ruta> RUTAS = List.of(
            new Ruta("GET", "/api/usuarios", "Lista usuarios"),
            new Ruta("GET", "/api/usuarios/{id}", "Detalle de usuario"),
            new Ruta("POST", "/api/usuarios", "Crea usuario"),
            new Ruta("PUT", "/api/usuarios/{id}", "Actualiza usuario"),
            new Ruta("DELETE", "/api/usuarios/{id}", "Elimina usuario")
    );

    /** GET / */
    @GetMapping("/")
    public Map<String, Object> indice() {
        return Map.of("servicio", "EventPass - MS Autenticación", "version", "1.0.0", "endpoints", RUTAS);
    }

}
