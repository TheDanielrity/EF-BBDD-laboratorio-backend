USE RestauranteReservasDB;
GO

SET XACT_ABORT ON;
BEGIN TRAN;

INSERT dbo.RESTAURANTE (nombre, direccion, telefono, aforo_total, activo)
VALUES (N'Casa Olivo Miraflores', N'Av. José Larco 550, Miraflores', '+5115550101', 12, 1);
DECLARE @miraflores INT = CONVERT(INT, SCOPE_IDENTITY());

INSERT dbo.RESTAURANTE (nombre, direccion, telefono, aforo_total, activo)
VALUES (N'La Huerta Barranco', N'Av. Grau 320, Barranco', '+5115550102', 16, 1);
DECLARE @barranco INT = CONVERT(INT, SCOPE_IDENTITY());

INSERT dbo.MESA (id_restaurante, numero_mesa, capacidad, ubicacion)
VALUES (@miraflores, 1, 2, N'Ventana'), (@miraflores, 2, 4, N'Salón'),
       (@miraflores, 3, 6, N'Terraza'), (@barranco, 1, 4, N'Salón'),
       (@barranco, 2, 4, N'Patio'), (@barranco, 3, 8, N'Salón privado');

INSERT dbo.CLIENTE (nombre, correo, telefono, documento_identidad)
VALUES (N'Lucía Torres', N'lucia.torres@example.test', '+51955501001', '90000101'),
       (N'Mateo Ramos', N'mateo.ramos@example.test', '+51955501002', '90000102'),
       (N'Sofía Pérez', N'sofia.perez@example.test', '+51955501003', '90000103');

DECLARE @inicio DATETIME2(3) = DATEADD(DAY, 1, SYSUTCDATETIME());
DECLARE @fin DATETIME2(3) = DATEADD(HOUR, 2, @inicio);

INSERT dbo.RESERVA (id_cliente, id_mesa, fecha_hora_inicio, fecha_hora_fin, cantidad_personas)
SELECT c.id_cliente, m.id_mesa, @inicio, @fin, 2
FROM dbo.CLIENTE AS c CROSS JOIN dbo.MESA AS m
WHERE c.correo = N'lucia.torres@example.test' AND m.id_restaurante = @miraflores AND m.numero_mesa = 1
UNION ALL
SELECT c.id_cliente, m.id_mesa, @inicio, @fin, 4
FROM dbo.CLIENTE AS c CROSS JOIN dbo.MESA AS m
WHERE c.correo = N'mateo.ramos@example.test' AND m.id_restaurante = @barranco AND m.numero_mesa = 1;

COMMIT;
GO
