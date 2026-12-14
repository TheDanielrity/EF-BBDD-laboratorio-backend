-- Ejecutar desde la raíz de restaurante-reservas-db con sqlcmd.
:On Error exit

:r ddl/01_creacion_tablas.sql
:r ddl/02_creacion_indices.sql
:r ddl/03_sp_registrar_reserva.sql
:r ddl/04_gestion_reservas.sql
:r dml/01_carga_inicial.sql
