# Base de datos de reservas de restaurantes

Este repositorio contiene los scripts y diagramas de SQL Server. El pipeline de CI/CD está en el [repositorio de la API](https://github.com/TheDanielrity/EF-laboratorio-backend).

## Inicializar la base

Desde la raíz de este repositorio, ejecuta [inicializar.sql](inicializar.sql) con `sqlcmd`. El archivo aplica todos los scripts en orden sobre SQL Server 2022 y se detiene si hay un error.

```powershell
sqlcmd -S localhost -E -b -f 65001 -i inicializar.sql
```

El ejemplo usa autenticación de Windows. Para autenticación de SQL Server, reemplaza `-E` por `-U tu_usuario`. Para usar SSMS, puedes ejecutar los cinco archivos manualmente en el orden de la tabla. Para inicializar desde Docker, sigue la guía del repositorio de la API.

## Orden de los scripts

| Orden | Archivo | Resultado |
| --- | --- | --- |
| 1 | [01_creacion_tablas.sql](ddl/01_creacion_tablas.sql) | Crea `RestauranteReservasDB`, cuatro tablas y sus restricciones. |
| 2 | [02_creacion_indices.sql](ddl/02_creacion_indices.sql) | Crea índices para mesas por restaurante y reservas por mesa o cliente. |
| 3 | [03_sp_registrar_reserva.sql](ddl/03_sp_registrar_reserva.sql) | Instala el procedimiento de alta de reservas. |
| 4 | [04_gestion_reservas.sql](ddl/04_gestion_reservas.sql) | Instala el procedimiento de reprogramación y cancelación. |
| 5 | [01_carga_inicial.sql](dml/01_carga_inicial.sql) | Inserta dos restaurantes, seis mesas, tres clientes y dos reservas. |

Aplica la creación de tablas, los índices y la carga una vez sobre una base nueva.
Si ya inicializaste la base con la versión anterior, ejecuta primero `ddl/04_gestion_reservas.sql` y luego `ddl/03_sp_registrar_reserva.sql`. Así se agrega `MESA.activo`, se conservan las filas existentes y el procedimiento de alta pasa a validar que la mesa y el restaurante estén activos.

Las horas de inicio y fin se guardan en UTC. Dos reservas consecutivas pueden compartir la hora de fin de una e inicio de la otra. Los procedimientos bloquean la fila de la mesa mientras comprueban disponibilidad. Una reserva cancelada se conserva con estado `CANCELADA` y deja de bloquear su horario.

## Verificación manual

En una base de prueba recién inicializada, ejecuta [validar_reservas.sql](tests/validar_reservas.sql). Comprueba la carga inicial, el rechazo de reservas cruzadas, la reprogramación y la reutilización de un horario cancelado. La prueba agrega reservas de demostración.

El [diagrama Mermaid](docs/diagrama_er.md) muestra las relaciones y [el archivo DBML](docs/diagrama_er.dbml) se puede importar en dbdiagram.io.
