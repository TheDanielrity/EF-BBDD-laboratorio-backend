USE RestauranteReservasDB;
GO

CREATE OR ALTER PROCEDURE dbo.sp_RegistrarReserva
    @id_cliente INT,
    @id_mesa INT,
    @fecha_hora_inicio DATETIME2(3),
    @fecha_hora_fin DATETIME2(3),
    @cantidad_personas INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        IF @fecha_hora_inicio IS NULL OR @fecha_hora_fin IS NULL
           OR @fecha_hora_fin <= @fecha_hora_inicio
            THROW 50001, N'El fin debe ser posterior al inicio.', 1;

        DECLARE @capacidad INT, @id_restaurante INT, @mesa_activa BIT;
        -- Serializa las altas de la misma mesa hasta el COMMIT.
        SELECT @capacidad = capacidad, @id_restaurante = id_restaurante, @mesa_activa = activo
        FROM dbo.MESA WITH (UPDLOCK, HOLDLOCK)
        WHERE id_mesa = @id_mesa;

        IF @capacidad IS NULL
            THROW 50002, N'La mesa indicada no existe.', 1;

        IF @mesa_activa = 0 OR NOT EXISTS (
            SELECT 1 FROM dbo.RESTAURANTE WITH (HOLDLOCK)
            WHERE id_restaurante = @id_restaurante AND activo = 1
        )
            THROW 50006, N'La mesa o su restaurante no están activos.', 1;
        IF @cantidad_personas IS NULL OR @cantidad_personas < 1 OR @cantidad_personas > @capacidad
            THROW 50003, N'La cantidad de personas está fuera de la capacidad de la mesa.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.CLIENTE WITH (HOLDLOCK) WHERE id_cliente = @id_cliente)
            THROW 50004, N'El cliente indicado no existe.', 1;

        IF EXISTS (
            SELECT 1
            FROM dbo.RESERVA
            WHERE id_mesa = @id_mesa AND estado = 'CONFIRMADA'
              AND fecha_hora_inicio < @fecha_hora_fin
              AND fecha_hora_fin > @fecha_hora_inicio
        )
            THROW 50005, N'La mesa ya tiene una reserva confirmada que cruza el horario solicitado.', 1;

        INSERT dbo.RESERVA (id_cliente, id_mesa, fecha_hora_inicio, fecha_hora_fin, cantidad_personas)
        VALUES (@id_cliente, @id_mesa, @fecha_hora_inicio, @fecha_hora_fin, @cantidad_personas);

        DECLARE @id_reserva INT = CONVERT(INT, SCOPE_IDENTITY());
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
