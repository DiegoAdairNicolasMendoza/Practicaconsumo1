# Biblioteca ITT – Consumo de API Spring Boot desde Flutter

Práctica de Desarrollo Móvil del Instituto Tecnológico de Tlaxiaco.

Backend en Spring Boot (puerto 8080) y app cliente en Flutter (puerto 8081) que usa Dio para consumir la API. Se implementaron las operaciones PUT y DELETE y se rediseñó la interfaz del catálogo de libros.

*Integrantes:* Diego Adair Nicolas Mendoza y Edgar Axel Sandoval Hernández
*Docente:* Josué Israel Vasquez Martínez


## Endpoints de la API

| Método | Ruta | Respuesta |
|---|---|---|
| GET | /api/libros | 200 OK |
| POST | /api/libros | 201 Created |
| PUT | /api/libros/{id} | 200 OK |
| DELETE | /api/libros/{id} | 204 No Content |