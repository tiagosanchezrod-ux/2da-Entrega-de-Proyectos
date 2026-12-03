-- Migration 002: normalize. Creates donantes and recepciones and MOVES the
-- rows out of recepciones_planas with INSERT ... SELECT (nothing is retyped).
-- Decomposition: recepciones_planas(R) -> donantes(id, tipo, nombre)
--                                         + recepciones(..., id_donante)
-- Dependency removed: (tipo_donante, nombre_donante) -> donor data repeated
-- on every reception row.

BEGIN;

CREATE TABLE donantes (
    id_donante     SERIAL PRIMARY KEY,
    tipo_donante   VARCHAR(30)  NOT NULL CHECK (
        tipo_donante IN ('DONANTE_EMPRESA', 'DONANTE_PARTICULAR')
    ),
    nombre_donante VARCHAR(150) NOT NULL CHECK (char_length(trim(nombre_donante)) > 0),
    UNIQUE (tipo_donante, nombre_donante)
);

CREATE TABLE recepciones (
    id_recepcion        SERIAL PRIMARY KEY,
    folio               VARCHAR(30) NOT NULL UNIQUE,
    fecha_recepcion     DATE NOT NULL DEFAULT CURRENT_DATE,
    id_donante          INTEGER NOT NULL REFERENCES donantes(id_donante)
                            ON DELETE RESTRICT ON UPDATE CASCADE,
    tipo_aparato        VARCHAR(120) NOT NULL CHECK (char_length(trim(tipo_aparato)) > 0),
    peso_kg             NUMERIC(10, 2) NOT NULL CHECK (peso_kg > 0),
    responsable_almacen VARCHAR(120) NOT NULL CHECK (char_length(trim(responsable_almacen)) > 0),
    estado              VARCHAR(40) NOT NULL DEFAULT 'En Desensamble' CHECK (
        estado IN ('En Desensamble', 'Clasificado', 'Enviado')
    )
);

INSERT INTO donantes (tipo_donante, nombre_donante)
SELECT DISTINCT tipo_donante, nombre_donante
FROM recepciones_planas
ORDER BY nombre_donante;

INSERT INTO recepciones (folio, fecha_recepcion, id_donante, tipo_aparato,
                         peso_kg, responsable_almacen, estado)
SELECT p.folio, p.fecha_recepcion, d.id_donante, p.tipo_aparato,
       p.peso_kg, p.responsable_almacen, p.estado
FROM recepciones_planas p
JOIN donantes d ON d.tipo_donante = p.tipo_donante
               AND d.nombre_donante = p.nombre_donante
ORDER BY p.fecha_recepcion, p.folio;

COMMIT;
