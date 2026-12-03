-- Migration 004: donors already registered that have not delivered anything yet.
-- They only fit in the normalized schema (the flat table had one row per
-- reception), and they make the set difference and the outer join meaningful.

INSERT INTO donantes (tipo_donante, nombre_donante) VALUES
    ('DONANTE_EMPRESA',    'Farmacias del Centro S.A.'),
    ('DONANTE_PARTICULAR', 'Ana Torres Vega'),
    ('DONANTE_EMPRESA',    'Constructora Aurora S.A.'),
    ('DONANTE_PARTICULAR', 'Pedro Salinas');
