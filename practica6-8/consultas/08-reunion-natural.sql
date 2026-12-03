-- Pregunta: ¿Qué donante entregó cada recepción?
-- Algebra: π folio, nombre_donante, tipo_aparato, peso_kg (recepciones ⋈ donantes)
-- Qué filas se pierden: los donantes sin recepciones no tienen pareja y no aparecen.
SELECT folio, nombre_donante, tipo_aparato, peso_kg
FROM recepciones NATURAL JOIN donantes
ORDER BY folio;
