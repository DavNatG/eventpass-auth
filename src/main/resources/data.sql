-- ============================================================
-- EventPass - MS Autenticación: carga inicial de datos (seed)
-- Sentencias idempotentes (H2 y PostgreSQL): pueden correr en
-- cada arranque y en cada réplica sin duplicar registros.
-- ============================================================

-- USUARIOS
-- ------------------------------------------------------------
INSERT INTO usuarios (nombre, email, password, rol)
SELECT 'Ana Contreras', 'ana@eventpass.cl', 'admin123', 'ADMIN'
WHERE NOT EXISTS (SELECT 1 FROM usuarios WHERE email = 'ana@eventpass.cl');

INSERT INTO usuarios (nombre, email, password, rol)
SELECT 'Ben Hidalgo', 'ben@eventpass.cl', 'compra123', 'COMPRADOR'
WHERE NOT EXISTS (SELECT 1 FROM usuarios WHERE email = 'ben@eventpass.cl');

INSERT INTO usuarios (nombre, email, password, rol)
SELECT 'Carla Sanhueza', 'carla@eventpass.cl', 'staff123', 'STAFF'
WHERE NOT EXISTS (SELECT 1 FROM usuarios WHERE email = 'carla@eventpass.cl');
