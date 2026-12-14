USE RestauranteReservasDB;
GO

-- Conserva las mesas existentes y las deja activas al actualizar una base anterior.
IF COL_LENGTH('dbo.MESA', 'activo') IS NULL
    ALTER TABLE dbo.MESA ADD activo BIT NOT NULL CONSTRAINT DF_MESA_activo DEFAULT (1);
GO

CREATE OR ALTER PROCEDURE dbo.sp_ActualizarReserva
    @id_reserva INT,
    @fecha_hora_inicio DATETIME2(3) = NULL,
    @fecha_hora_fin DATETIME2(3) = NULL,
    @cantidad_personas INT = NULL,
    @cancelar BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @id_mesa INT, @id_restaurante INT, @capacidad INT, @mesa_activa BIT;
        DECLARE @estado VARCHAR(15), @inicio DATETIME2(3), @fin DATETIME2(3), @personas INT;

        SELECT @id_mesa = id_mesa FROM dbo.RESERVA WHERE id_reserva = @id_reserva;
        IF @id_mesa IS NULL
            THROW 50007, N'La reserva indicada no existe.', 1;

        -- Usa el mismo bloqueo de mesa que sp_RegistrarReserva.
        SELECT @id_restaurante = id_restaurante, @capacidad = capacidad, @mesa_activa = activo
        FROM dbo.MESA WITH (UPDLOCK, HOLDLOCK) WHERE id_mesa = @id_mesa;

        SELECT @estado = estado, @inicio = fecha_hora_inicio,
               @fin = fecha_hora_fin, @personas = cantidad_personas
        FROM dbo.RESERVA WITH (UPDLOCK, HOLDLOCK) WHERE id_reserva = @id_reserva;
        IF @estado IS NULL
            THROW 50007, N'La reserva indicada no existe.', 1;

        IF @cancelar = 1
        BEGIN
            IF @estado = 'CONFIRMADA'
                UPDATE dbo.RESERVA SET estado = 'CANCELADA' WHERE id_reserva = @id_reserva;
        END
        ELSE
        BEGIN
            IF @estado = 'CANCELADA'
                THROW 50008, N'Una reserva cancelada no se puede reprogramar.', 1;
            IF @mesa_activa = 0 OR NOT EXISTS (
                SELECT 1 FROM dbo.RESTAURANTE WITH (HOLDLOCK)
                WHERE id_restaurante = @id_restaurante AND activo = 1
            )
                THROW 50006, N'La mesa o su restaurante no están activos.', 1;

            SET @inicio = COALESCE(@fecha_hora_inicio, @inicio);
            SET @fin = COALESCE(@fecha_hora_fin, @fin);
            SET @personas = COALESCE(@cantidad_personas, @personas);

            IF @fin <= @inicio
                THROW 50001, N'El fin debe ser posterior al inicio.', 1;
            IF @personas < 1 OR @personas > @capacidad
                THROW 50003, N'La cantidad de personas está fuera de la capacidad de la mesa.', 1;
            IF EXISTS (
                SELECT 1 FROM dbo.RESERVA
                WHERE id_mesa = @id_mesa AND id_reserva <> @id_reserva AND estado = 'CONFIRMADA'
                  AND fecha_hora_inicio < @fin AND fecha_hora_fin > @inicio
            )
                THROW 50005, N'La mesa ya tiene una reserva confirmada que cruza el horario solicitado.', 1;

            UPDATE dbo.RESERVA
            SET fecha_hora_inicio = @inicio, fecha_hora_fin = @fin, cantidad_personas = @personas
            WHERE id_reserva = @id_reserva;
        END;

        COMMIT;

        SELECT id_reserva, id_cliente, id_mesa, fecha_hora_inicio, fecha_hora_fin,
               cantidad_personas, estado, fecha_creacion, @id_restaurante AS id_restaurante
        FROM dbo.RESERVA WHERE id_reserva = @id_reserva;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        THROW;
    END CATCH;
END;
GO
