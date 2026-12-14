# Diagrama entidad-relación

```mermaid
erDiagram
    RESTAURANTE ||--o{ MESA : contiene
    CLIENTE ||--o{ RESERVA : realiza
    MESA ||--o{ RESERVA : recibe

    RESTAURANTE {
        INT id_restaurante PK
        NVARCHAR(100) nombre
        NVARCHAR(200) direccion
        VARCHAR(20) telefono
        INT aforo_total
        BIT activo
    }
    MESA {
        INT id_mesa PK
        INT id_restaurante FK
        INT numero_mesa
        INT capacidad
        NVARCHAR(60) ubicacion
        BIT activo
    }
    CLIENTE {
        INT id_cliente PK
        NVARCHAR(100) nombre
        NVARCHAR(150) correo UK
        VARCHAR(20) telefono
        VARCHAR(20) documento_identidad
    }
    RESERVA {
        INT id_reserva PK
        INT id_cliente FK
        INT id_mesa FK
        DATETIME2(3) fecha_hora_inicio
        DATETIME2(3) fecha_hora_fin
        INT cantidad_personas
        VARCHAR(15) estado
        DATETIME2(3) fecha_creacion
    }
```

Todas las claves primarias son `IDENTITY(1,1)`. El número de mesa es único dentro de cada restaurante. El [archivo DBML](diagrama_er.dbml) se puede importar en dbdiagram.io para exportar el gráfico.
