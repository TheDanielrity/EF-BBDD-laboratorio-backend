USE RestauranteReservasDB;
GO

-- Cubre el listado y garantiza que el numero de mesa sea unico por local.
CREATE UNIQUE NONCLUSTERED INDEX IX_Mesa_IdRestaurante
ON dbo.MESA(id_restaurante, numero_mesa) INCLUDE (capacidad, ubicacion);
GO

-- Apoya la búsqueda de reservas confirmadas que cruzan el intervalo de una mesa.
CREATE NONCLUSTERED INDEX IX_Reserva_Mesa_Fechas
ON dbo.RESERVA(id_mesa, estado, fecha_hora_inicio) INCLUDE (fecha_hora_fin);
GO

-- Apoya búsquedas por cliente ordenadas por fecha.
CREATE NONCLUSTERED INDEX IX_Reserva_IdCliente
ON dbo.RESERVA(id_cliente, fecha_hora_inicio DESC);
GO
