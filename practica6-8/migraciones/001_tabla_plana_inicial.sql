-- Migration 001: starting point (denormalized, already populated).
-- Represents the flat table the team had before normalizing: one row per
-- reception, with the donor data repeated on every row.
-- Rows 089, 088 and 092 come from the project's original seed data and RelaX
-- group; the other rows are sample data written for this practice.

CREATE TABLE recepciones_planas (
    folio               VARCHAR(30)   NOT NULL,
    fecha_recepcion     DATE          NOT NULL,
    tipo_donante        VARCHAR(30)   NOT NULL,
    nombre_donante      VARCHAR(150)  NOT NULL,
    tipo_aparato        VARCHAR(120)  NOT NULL,
    peso_kg             NUMERIC(10,2) NOT NULL,
    responsable_almacen VARCHAR(120)  NOT NULL,
    estado              VARCHAR(40)   NOT NULL
);

INSERT INTO recepciones_planas VALUES
 ('REC-2026-088','2026-10-10','DONANTE_PARTICULAR','Juanito Pérez Gómez','Laptops viejas y Celulares',15.50,'Ana Ramírez','Clasificado'),
 ('REC-2026-089','2026-10-11','DONANTE_EMPRESA','Servicios Digitales S.A.','Servidores de Rack',320.00,'Carlos Mendoza','En Desensamble'),
 ('REC-2026-090','2026-10-14','DONANTE_EMPRESA','Colegio Técnico del Norte','Computadoras de escritorio',180.00,'Ana Ramírez','Clasificado'),
 ('REC-2026-091','2026-10-16','DONANTE_PARTICULAR','María Fernanda López','Televisores LCD',35.00,'Pedro','En Desensamble'),
 ('REC-2026-092','2026-10-18','DONANTE_PARTICULAR','Santiago','Telefono',500.00,'Pedro','En Desensamble'),
 ('REC-2026-093','2026-10-21','DONANTE_EMPRESA','Banco Regional S.A.','Cajeros automáticos',410.00,'Carlos Mendoza','Enviado'),
 ('REC-2026-094','2026-10-23','DONANTE_PARTICULAR','Luis Hernández Ruiz','Consolas de videojuegos',8.40,'Ana Ramírez','Clasificado'),
 ('REC-2026-095','2026-10-27','DONANTE_EMPRESA','Servicios Digitales S.A.','Switches de red',48.00,'Carlos Mendoza','Clasificado'),
 ('REC-2026-097','2026-11-03','DONANTE_PARTICULAR','Juanito Pérez Gómez','Impresoras',22.30,'Pedro','En Desensamble'),
 ('REC-2026-099','2026-11-06','DONANTE_EMPRESA','Colegio Técnico del Norte','Teclados y ratones',12.00,'Ana Ramírez','Enviado'),
 ('REC-2026-100','2026-11-10','DONANTE_EMPRESA','Banco Regional S.A.','Impresoras',60.00,'Carlos Mendoza','Clasificado'),
 ('REC-2026-101','2026-11-12','DONANTE_EMPRESA','Servicios Digitales S.A.','Monitores CRT',120.00,'Pedro','Enviado');
