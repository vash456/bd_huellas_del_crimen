-- =====================================================
-- CREACIÓN BASE DE DATOS
-- =====================================================
CREATE DATABASE DB_JUEGO_HUELLAS_DEL_CRIMENv2;
GO
USE DB_JUEGO_HUELLAS_DEL_CRIMENv2;
GO

-- =====================================================
-- TABLAS PRINCIPALES
-- =====================================================

-- Usuarios
CREATE TABLE usuarios (
    nickname VARCHAR(50) PRIMARY KEY,
    correo VARCHAR(100) NOT NULL,
    pais VARCHAR(50) NOT NULL,
    fecha_registro DATE DEFAULT GETDATE()
);

-- Escenarios
CREATE TABLE escenarios (
    id_escenario INT IDENTITY(1,1) PRIMARY KEY,
    nombre VARCHAR(100),
    imagen VARCHAR(100)
);

-- Personajes
CREATE TABLE personajes (
    id_personaje INT IDENTITY(1,1) PRIMARY KEY,
    nombre_completo VARCHAR(100),
    edad TINYINT,
    ocupacion VARCHAR(100),
    caracteristica1 VARCHAR(50),
    caracteristica2 VARCHAR(50),
    caracteristica3 VARCHAR(50),
    imagen VARCHAR(100)
);

-- Pistas
CREATE TABLE pistas (
    id_pista INT IDENTITY(1,1) PRIMARY KEY,
    nombre_pista VARCHAR(100),
    descripcion TEXT,
    imagen VARCHAR(100),
    id_escenario INT,
    FOREIGN KEY (id_escenario) REFERENCES escenarios(id_escenario)
);

-- Preguntas
CREATE TABLE preguntas (
    id_pregunta INT IDENTITY(1,1) PRIMARY KEY,
    pregunta TEXT,
    respuesta_esperada TEXT
);

-- Relación preguntas - personajes
CREATE TABLE preguntas_personaje (
    id_pregunta_personaje INT IDENTITY(1,1) PRIMARY KEY,
    id_personaje INT,
    id_pregunta INT,
    respuesta TEXT,
    FOREIGN KEY (id_personaje) REFERENCES personajes(id_personaje),
    FOREIGN KEY (id_pregunta) REFERENCES preguntas(id_pregunta)
);

-- Causa Asesinato
CREATE TABLE causa_asesinato (
    id_causa INT IDENTITY(1,1) PRIMARY KEY,
    nombre_causa VARCHAR (100),
    descripcion TEXT
);

-- Juegos
CREATE TABLE juego (
    id_juego INT IDENTITY(1,1) PRIMARY KEY,
    id_pregunta INT,
    id_escenario INT,
    id_pista INT,
    nickname VARCHAR(50),
    estado VARCHAR(20) DEFAULT 'EN_PROGRESO',
    fecha_inicio DATE DEFAULT GETDATE(),
    fecha_fin DATE,
    CONSTRAINT fk_juego_preguntas FOREIGN KEY (id_pregunta) REFERENCES preguntas(id_pregunta),
    CONSTRAINT fk_juego_escenario FOREIGN KEY (id_escenario) REFERENCES escenarios(id_escenario),
    CONSTRAINT fk_juego_pistas FOREIGN KEY (id_pista) REFERENCES pistas(id_pista),
    CONSTRAINT fk_juego_usuarios FOREIGN KEY (nickname) REFERENCES usuarios(nickname)
);

-- Personajes en juego
CREATE TABLE personajes_en_juego (
    id_personaje_en_juego INT IDENTITY(1,1) PRIMARY KEY,
    id_juego INT,
    id_personaje INT,
    id_causa INT,
    rol VARCHAR(20), -- 'testigo', 'culpable', 'sospechoso'
    CONSTRAINT fk_personajejuego_juego FOREIGN KEY (id_juego) REFERENCES juego(id_juego),
    CONSTRAINT fk_personajejuego_personaje FOREIGN KEY (id_personaje) REFERENCES personajes(id_personaje),
    CONSTRAINT fk_personajejuego_causa FOREIGN KEY (id_causa) REFERENCES causa_asesinato (id_causa)
);

-- Acciones jugador
CREATE TABLE acciones_jugador (
    id_accion INT IDENTITY(1,1) PRIMARY KEY,
    id_juego INT,
    nickname VARCHAR(50),
    tipo_accion VARCHAR(50), -- 'mirar','hablar','recoger','usar','moverse'
    id_objetivo INT NULL,    -- id_personaje, id_pista, id_escenario
    descripcion TEXT,
    fecha_accion DATETIME DEFAULT GETDATE(),
    CONSTRAINT fk_accionesjugador_juego FOREIGN KEY (id_juego) REFERENCES juego(id_juego),
    CONSTRAINT fk_accionesjugador_usuarios FOREIGN KEY (nickname) REFERENCES usuarios(nickname)
);

-- Pistas descubiertas
CREATE TABLE pistas_descubiertas (
    id_pista_descubierta INT IDENTITY(1,1) PRIMARY KEY,
    id_juego INT,
    id_pista INT,
    encontrada BIT DEFAULT 0,
    fecha_descubierta DATETIME DEFAULT GETDATE(),
    CONSTRAINT fk_pistasdescubiertas_juego FOREIGN KEY (id_juego) REFERENCES juego(id_juego),
    CONSTRAINT fk_pistasdescubiertas_pistas FOREIGN KEY (id_pista) REFERENCES pistas(id_pista)
);

-- =====================================================
-- TABLAS NUEVAS: NARRACIÓN Y ORDEN DE HISTORIA
-- =====================================================

-- Narración (texto del narrador)
CREATE TABLE narracion (
    id_narracion INT IDENTITY(1,1) PRIMARY KEY,
    texto TEXT,
    orden INT
);

-- Eventos Historia (timeline de la partida)
CREATE TABLE eventos_historia (
    id_evento INT IDENTITY(1,1) PRIMARY KEY,
    orden INT NOT NULL,
    tipo_evento VARCHAR(50), -- 'narrador','dialogo','pregunta','pista','accion'
    id_referencia INT,       -- apunta a narrador.id_narrador, preguntas.id_pregunta, pistas.id_pista, etc.
    descripcion TEXT,
    id_escenario INT NULL,
    FOREIGN KEY (id_escenario) REFERENCES escenarios(id_escenario)
);


USE DB_JUEGO_HUELLAS_DEL_CRIMENv2;

-- =========================================
-- USUARIOS
-- =========================================
INSERT INTO usuarios (nickname, correo, pais) VALUES
('Detective_Bryan', 'bryan@example.com', 'Colombia');

-- =========================================
-- ESCENARIOS
-- =========================================
INSERT INTO escenarios (nombre, imagen) VALUES
('Mansión Holloway - Sala Principal', 'sala_principal.jpg'),
('Biblioteca Oscura', 'biblioteca.jpg'),
('Jardín de Rosas', 'jardin.jpg'),
('Habitación del Señor Holloway', 'habitacion.jpg');

-- =========================================
-- PERSONAJES
-- =========================================
INSERT INTO personajes (nombre_completo, edad, ocupacion, caracteristica1, caracteristica2, caracteristica3, imagen) VALUES
('Clara Holloway', 28, 'Esposa del difunto', 'Elegante', 'Reservada', 'Melancólica', 'clara.jpg'),
('Thomas Reed', 35, 'Mayordomo', 'Leal', 'Discreto', 'Conocedor de secretos', 'thomas.jpg'),
('Elena Duarte', 40, 'Amiga cercana', 'Ambiciosa', 'Encantadora', 'Manipuladora', 'elena.jpg'),
('Señor Holloway', 50, 'Empresario', 'Rico', 'Autoritario', 'Distante', 'holloway.jpg');

-- =========================================
-- PISTAS
-- =========================================
INSERT INTO pistas (nombre_pista, descripcion, imagen, id_escenario) VALUES
('Copa de vino rota', 'Una copa rota con restos de vino y un extraño polvo blanco.', 'copa.jpg', 1),
('Carta amenazante', 'Una carta escrita a mano que dice: "Pagarás por lo que hiciste".', 'carta.jpg', 2),
('Llave antigua', 'Llave que abre un cajón secreto en la habitación del señor Holloway.', 'llave.jpg', 2),
('Diario personal', 'Diario de Holloway con notas sobre disputas financieras.', 'diario.jpg', 4);

-- =========================================
-- CAUSA ASESINATO
-- =========================================
INSERT INTO causa_asesinato (nombre_causa, descripcion) VALUES
('Venganza', 'El crimen fue motivado por resentimiento personal.'),
('Interés Económico', 'El asesino buscaba heredar o beneficiarse de la fortuna de Holloway.'),
('Secreto Oculto', 'Un secreto revelado llevó al crimen.');

-- =========================================
-- PREGUNTAS
-- =========================================
INSERT INTO preguntas (pregunta, respuesta_esperada) VALUES
('¿Dónde estaba usted la noche del asesinato?', 'En su habitación.'),
('¿Conocía de las amenazas al señor Holloway?', 'Sí, había escuchado rumores.'),
('¿Reconoce esta copa rota?', 'Parece ser de la sala principal.'),
('¿Qué sabe sobre las deudas de Holloway?', 'Tenía varios enemigos financieros.');

-- =========================================
-- RELACIÓN PREGUNTAS - PERSONAJE
-- =========================================
INSERT INTO preguntas_personaje (id_personaje, id_pregunta, respuesta) VALUES
(1, 1, 'Estaba en mi habitación, escuché ruidos pero no salí.'),
(1, 2, 'Sí, vi a mi esposo recibir varias cartas extrañas.'),
(2, 1, 'Me encontraba cerrando la mansión, revisando puertas y ventanas.'),
(2, 3, 'Esa copa la vi en la sala, pero estaba intacta antes.'),
(3, 4, 'Sé que Holloway debía dinero, y enemigos no le faltaban.'),
(3, 2, 'No, yo no sabía nada de amenazas.'),
(4, 1, 'Yo… no recuerdo, bebí demasiado vino esa noche.');

-- =========================================
-- JUEGO
-- =========================================
INSERT INTO juego (id_pregunta, id_escenario, id_pista, nickname) VALUES
(1, 1, 1, 'Detective_Bryan');

-- =========================================
-- PERSONAJES EN JUEGO
-- =========================================
INSERT INTO personajes_en_juego (id_juego, id_personaje, id_causa, rol) VALUES
(1, 1, 2, 'testigo'),
(1, 2, 3, 'testigo'),
(1, 3, 1, 'culpable'),
(1, 4, NULL, 'victima');

-- =========================================
-- NARRACION (sin id_escenario)
-- =========================================
INSERT INTO narracion (texto, orden) VALUES
('Una tormenta azotaba la Mansión Holloway mientras un crimen estaba por cometerse.', 1),
('El cuerpo del Señor Holloway yace en la sala principal. El ambiente es tenso.', 2),
('El detective entra en la biblioteca, donde un silencio inquietante lo recibe.', 3),
('En el jardín, la luna ilumina rosas marchitas y huellas misteriosas.', 4),
('El diario encontrado en la habitación revela secretos oscuros de Holloway.', 5);

-- =========================================
-- EVENTOS HISTORIA (con id_escenario si aplica)
-- =========================================
INSERT INTO eventos_historia (orden, tipo_evento, id_referencia, descripcion, id_escenario) VALUES
(1, 'narracion', 1, 'Se presenta la introducción de la tormenta y la mansión.', 1),
(2, 'narracion', 2, 'Se describe el hallazgo del cadáver en la sala principal.', 1),
(3, 'pregunta', 1, 'El detective interroga a Clara Holloway.', 1),
(4, 'pregunta', 2, 'El detective pregunta sobre las amenazas.', 1),
(5, 'pista', 1, 'Se descubre la copa rota con polvo extraño.', 1),
(6, 'narracion', 3, 'El detective entra a la biblioteca y nota el silencio inquietante.', 2),
(7, 'pista', 2, 'Encuentra la carta amenazante en la biblioteca.', 2),
(8, 'pista', 3, 'Encuentra la llave antigua en la biblioteca.', 2),
(9, 'narracion', 4, 'El detective explora el jardín bajo la luz de la luna.', 3),
(10, 'pista', 4, 'Encuentra el diario con las disputas financieras.', 4),
(11, 'pregunta', 4, 'Se interroga a Elena sobre las deudas de Holloway.', 4),
(12, 'narracion', 5, 'El diario confirma que las deudas fueron el motivo del crimen.', 4),
(13, 'accion', NULL, 'El detective reúne a todos y acusa a Elena Duarte como culpable.', 1);

SELECT 
    eh.orden,
    eh.tipo_evento,
    COALESCE(n.texto, p.pregunta, ps.nombre_pista, eh.descripcion) AS contenido,
    per.nombre_completo AS personaje,
    pp.respuesta AS respuesta_personaje,
    esc.nombre AS escenario
FROM eventos_historia eh
LEFT JOIN narracion n
    ON eh.tipo_evento = 'narracion'
    AND eh.id_referencia = n.id_narracion
LEFT JOIN preguntas p
    ON eh.tipo_evento = 'pregunta'
    AND eh.id_referencia = p.id_pregunta
LEFT JOIN preguntas_personaje pp
    ON p.id_pregunta = pp.id_pregunta
LEFT JOIN personajes per
    ON pp.id_personaje = per.id_personaje
LEFT JOIN pistas ps
    ON eh.tipo_evento = 'pista'
    AND eh.id_referencia = ps.id_pista
LEFT JOIN escenarios esc
    ON eh.id_escenario = esc.id_escenario
    OR ps.id_escenario = esc.id_escenario
ORDER BY eh.orden;


