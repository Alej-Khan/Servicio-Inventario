# servicio-inventario

Proyecto Spring Boot 3 (Maven) - Servicio de inventario

Dependencias incluidas:
- Spring Web
- Spring Data JPA
- H2 Database
- Lombok

Requisitos:
- Java 17+
- Maven 3.8+

¿Cómo compilar y ejecutar?

1. Compilar:

```bash
mvn clean package
```

2. Ejecutar:

```bash
java -jar target/servicio-inventario-0.0.1-SNAPSHOT.jar
```

3. Acceder a la consola H2 (si está habilitada):
- URL: http://localhost:8080/h2-console
- JDBC URL: jdbc:h2:mem:testdb
- User: sa
- Password: (vacío)
