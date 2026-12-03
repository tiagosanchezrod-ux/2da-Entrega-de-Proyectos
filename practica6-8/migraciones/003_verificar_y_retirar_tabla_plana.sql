-- Migration 003: prove the decomposition lost nothing, then retire the flat table.
-- Lossless join check: rebuilding donantes JOIN recepciones must give exactly the
-- original rows (EXCEPT in both directions is empty) and the same row count.
-- If anything fails, the exception stops the container initialization.

DO $$
DECLARE
    n_plana INT; n_recep INT; n_perdidas INT; n_espurias INT;
BEGIN
    SELECT COUNT(*) INTO n_plana FROM recepciones_planas;
    SELECT COUNT(*) INTO n_recep FROM recepciones;
    IF n_plana <> n_recep THEN
        RAISE EXCEPTION 'Migration lost rows: % flat vs % normalized', n_plana, n_recep;
    END IF;

    SELECT COUNT(*) INTO n_perdidas FROM (
        SELECT folio, fecha_recepcion, tipo_donante, nombre_donante, tipo_aparato,
               peso_kg, responsable_almacen, estado FROM recepciones_planas
        EXCEPT
        SELECT r.folio, r.fecha_recepcion, d.tipo_donante, d.nombre_donante,
               r.tipo_aparato, r.peso_kg, r.responsable_almacen, r.estado
        FROM recepciones r JOIN donantes d USING (id_donante)
    ) x;

    SELECT COUNT(*) INTO n_espurias FROM (
        SELECT r.folio, r.fecha_recepcion, d.tipo_donante, d.nombre_donante,
               r.tipo_aparato, r.peso_kg, r.responsable_almacen, r.estado
        FROM recepciones r JOIN donantes d USING (id_donante)
        EXCEPT
        SELECT folio, fecha_recepcion, tipo_donante, nombre_donante, tipo_aparato,
               peso_kg, responsable_almacen, estado FROM recepciones_planas
    ) y;

    IF n_perdidas <> 0 OR n_espurias <> 0 THEN
        RAISE EXCEPTION 'Not lossless: % lost rows, % spurious rows', n_perdidas, n_espurias;
    END IF;

    RAISE NOTICE 'Migration check OK: % rows moved, lossless join verified', n_recep;
END $$;

DROP TABLE recepciones_planas;
