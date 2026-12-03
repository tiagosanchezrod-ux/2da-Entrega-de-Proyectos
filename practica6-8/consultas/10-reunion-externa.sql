-- Pregunta: ¿Qué folios tiene cada donante, incluyendo a los que no han entregado nada?
-- Algebra: π nombre_donante, folio (donantes ⟕ recepciones)
-- Qué filas se conservan: los donantes sin recepciones salen con folio vacío (NULL).
SELECT d.nombre_donante, r.folio
FROM donantes d LEFT JOIN recepciones r ON r.id_donante = d.id_donante
ORDER BY d.nombre_donante, r.folio;
