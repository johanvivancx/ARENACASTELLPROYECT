-- schema.sql
-- Proyecto: ARENA CASTELL
-- Motor: PostgreSQL

-- 1. Tablas principales de Usuarios
CREATE TABLE usuarios (
    id_usuario SERIAL PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    cedula VARCHAR(10) UNIQUE NOT NULL CHECK (LENGTH(cedula) = 10), -- Validación de cédula ecuatoriana
    correo VARCHAR(150) UNIQUE NOT NULL,
    telefono VARCHAR(15),
    password_hash VARCHAR(255) NOT NULL,
    rol VARCHAR(20) DEFAULT 'CLIENTE' CHECK (rol IN ('ADMIN', 'CLIENTE')),
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Torneos y Equipos
CREATE TABLE torneos (
    id_torneo SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    fecha_inicio DATE NOT NULL,
    costo_inscripcion NUMERIC(10, 2) DEFAULT 0.00,
    estado VARCHAR(20) DEFAULT 'ABIERTO' CHECK (estado IN ('ABIERTO', 'EN CURSO', 'FINALIZADO'))
);

CREATE TABLE equipos (
    id_equipo SERIAL PRIMARY KEY,
    id_representante INT REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
    id_torneo INT REFERENCES torneos(id_torneo) ON DELETE SET NULL,
    nombre_equipo VARCHAR(100) NOT NULL,
    fecha_inscripcion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado_pago VARCHAR(20) DEFAULT 'PENDIENTE' CHECK (estado_pago IN ('PENDIENTE', 'PAGADO'))
);

-- Jugadores de cada equipo
CREATE TABLE jugadores (
    id_jugador SERIAL PRIMARY KEY,
    id_equipo INT REFERENCES equipos(id_equipo) ON DELETE CASCADE,
    nombre VARCHAR(150) NOT NULL,
    cedula VARCHAR(10) NOT NULL CHECK (LENGTH(cedula) = 10),
    correo VARCHAR(150),
    telefono VARCHAR(15),
    numero_camiseta INT CHECK (numero_camiseta >= 1 AND numero_camiseta <= 99),
    foto_url VARCHAR(255)
);

-- Regla de Negocio (Trigger): Límite de 20 jugadores por equipo
CREATE OR REPLACE FUNCTION limitar_jugadores()
RETURNS TRIGGER AS $$
DECLARE
    cantidad INT;
BEGIN
    SELECT COUNT(*) INTO cantidad FROM jugadores WHERE id_equipo = NEW.id_equipo;
    IF cantidad >= 20 THEN
        RAISE EXCEPTION 'Un equipo no puede tener más de 20 jugadores inscritos.';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_limitar_jugadores
BEFORE INSERT ON jugadores
FOR EACH ROW EXECUTE PROCEDURE limitar_jugadores();

-- 3. Escuela de Fútbol "Súper Chaca"
CREATE TABLE escuela_inscripciones (
    id_inscripcion SERIAL PRIMARY KEY,
    id_usuario INT REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
    categoria VARCHAR(20) NOT NULL CHECK (categoria IN ('SUB 8', 'SUB 9', 'SUB 10', 'SUB 11', 'SUB 12', 'SUB 13', 'SUB 14', 'SUB 15', 'SUB 16', 'SUB 18')),
    fecha_inscripcion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado_pago_inicial VARCHAR(20) DEFAULT 'PENDIENTE' CHECK (estado_pago_inicial IN ('PENDIENTE', 'PAGADO'))
);

-- Historial de pagos generales
CREATE TABLE pagos (
    id_pago SERIAL PRIMARY KEY,
    id_usuario INT REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
    concepto VARCHAR(100) NOT NULL, -- Ej: 'Inscripción Torneo', 'Inscripción Súper Chaca ($80)', 'Mensualidad Súper Chaca ($50)'
    monto NUMERIC(10, 2) NOT NULL CHECK (monto >= 0),
    metodo_pago VARCHAR(50) NOT NULL CHECK (metodo_pago IN ('TRANSFERENCIA', 'TARJETA DE DEBITO', 'TARJETA DE CREDITO')),
    fecha_pago TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Regla de Negocio (Stored Procedure): Registrar pago de mensualidad de Súper Chaca
CREATE OR REPLACE PROCEDURE registrar_mensualidad_chaca(
    p_id_usuario INT,
    p_metodo_pago VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Validar que el usuario esté inscrito en la escuela
    IF NOT EXISTS (SELECT 1 FROM escuela_inscripciones WHERE id_usuario = p_id_usuario) THEN
        RAISE EXCEPTION 'El usuario no está inscrito en la escuela Súper Chaca.';
    END IF;

    -- Insertar el registro del pago de la mensualidad (50$)
    INSERT INTO pagos (id_usuario, concepto, monto, metodo_pago)
    VALUES (p_id_usuario, 'Mensualidad Súper Chaca', 50.00, p_metodo_pago);
    
    COMMIT;
END;
$$;

-- 4. Reservas de Cancha
CREATE TABLE reservas (
    id_reserva SERIAL PRIMARY KEY,
    id_usuario INT REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
    motivo VARCHAR(50) NOT NULL CHECK (motivo IN ('PARTIDO', 'CUMPLEAÑOS', 'EVENTO PRIVADO')),
    fecha_inicio TIMESTAMP NOT NULL,
    fecha_fin TIMESTAMP NOT NULL,
    estado VARCHAR(20) DEFAULT 'CONFIRMADA' CHECK (estado IN ('CONFIRMADA', 'CANCELADA')),
    CHECK (fecha_fin > fecha_inicio)
);

-- Regla de Negocio (Trigger): Evitar solapamiento de reservas (Overlapping)
CREATE OR REPLACE FUNCTION evitar_solapamiento_reservas()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM reservas 
        WHERE estado = 'CONFIRMADA'
        AND NEW.fecha_inicio < fecha_fin 
        AND NEW.fecha_fin > fecha_inicio
    ) THEN
        RAISE EXCEPTION 'El horario seleccionado ya está reservado por otra persona.';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_solapamiento_reservas
BEFORE INSERT OR UPDATE ON reservas
FOR EACH ROW EXECUTE PROCEDURE evitar_solapamiento_reservas();
