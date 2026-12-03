-- Generates the RelaX group (editor de grupo) from the live database.
-- Sample: up to 30 receptions; donors referenced by them, plus other donors
-- until 30 (so the sample is 10-30 rows per table and keeps referential integrity).
-- Run: psql -X -q -At -f exportar-grupo.sql -o grupo.txt
WITH rec AS (
    SELECT * FROM recepciones ORDER BY id_recepcion LIMIT 30
),
usados AS (
    SELECT DISTINCT id_donante FROM rec
),
don AS (
    (SELECT * FROM donantes WHERE id_donante IN (SELECT id_donante FROM usados))
    UNION
    (SELECT * FROM donantes
      WHERE id_donante NOT IN (SELECT id_donante FROM usados)
      ORDER BY id_donante
      LIMIT GREATEST(0, 30 - (SELECT COUNT(*) FROM usados)))
)
SELECT 'group: EcoTrace' || E'\n\n'
    || 'donantes = {' || E'\n'
    || '  id_donante:number, tipo_donante:string, nombre_donante:string' || E'\n'
    || (SELECT string_agg(format('  %s, %L, %L', id_donante, tipo_donante, nombre_donante),
                          E'\n' ORDER BY id_donante) FROM don)
    || E'\n}\n\n'
    || 'recepciones = {' || E'\n'
    || '  id_recepcion:number, folio:string, fecha_recepcion:date, id_donante:number, tipo_aparato:string, peso_kg:number, responsable_almacen:string, estado:string' || E'\n'
    || (SELECT string_agg(format('  %s, %L, %L, %s, %L, %s, %L, %L',
                                 id_recepcion, folio, fecha_recepcion, id_donante,
                                 tipo_aparato, peso_kg, responsable_almacen, estado),
                          E'\n' ORDER BY id_recepcion) FROM rec)
    || E'\n}';
