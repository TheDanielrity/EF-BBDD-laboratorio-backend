USE RestauranteReservasDB;
GO

IF (SELECT COUNT(*) FROM dbo.RESTAURANTE) <> 2
   OR (SELECT COUNT(*) FROM dbo.MESA) <> 6
   OR (SELECT COUNT(*) FROM dbo.CLIENTE) <> 3
   OR (SELECT COUNT(*) FROM dbo.RESERVA) <> 2
    THROW 51000, N'La carga inicial no contiene los registros esperados.', 1;

DECLARE @cliente INT = (SELECT MIN(id_cliente) FROM dbo.CLIENTE);
DECLARE @mesa INT = (SELECT MIN(id_mesa) FROM dbo.MESA);
DECLARE @inicio DATETIME2(3) = DATEADD(DAY, 30, SYSUTCDATETIME());
DECLARE @fin DATETIME2(3) = DATEADD(HOUR, 1, @inicio);
DECLARE @finExtenso DATETIME2(3) = DATEADD(HOUR, 1, @fin);
DECLARE @reserva INT;

EXEC dbo.sp_RegistrarReserva @cliente, @mesa, @inicio, @fin, 2;
SELECT @reserva = id_reserva FROM dbo.RESERVA
WHERE id_mesa = @mesa AND fecha_hora_inicio = @inicio AND estado = 'CONFIRMADA';
IF @reserva IS NULL
    THROW 51001, N'La reserva de prueba no se registró.', 1;

BEGIN TRY
    EXEC dbo.sp_RegistrarReserva @cliente, @mesa, @inicio, @fin, 2;
    THROW 51002, N'El procedimiento aceptó un cruce de horario.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 50005 THROW;
END CATCH;

EXEC dbo.sp_RegistrarReserva @cliente, @mesa, @fin, @finExtenso, 2;
BEGIN TRY
    EXEC dbo.sp_ActualizarReserva @id_reserva = @reserva, @fecha_hora_fin = @finExtenso;
    THROW 51003, N'La reprogramación aceptó un cruce de horario.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 50005 THROW;
END CATCH;

EXEC dbo.sp_ActualizarReserva @id_reserva = @reserva, @cancelar = 1;
IF NOT EXISTS (SELECT 1 FROM dbo.RESERVA WHERE id_reserva = @reserva AND estado = 'CANCELADA')
    THROW 51004, N'La cancelación no conservó el estado esperado.', 1;

EXEC dbo.sp_RegistrarReserva @cliente, @mesa, @inicio, @fin, 2;
PRINT N'OK: carga inicial, cruce, reprogramación, cancelación y reutilización del horario.';
GO
