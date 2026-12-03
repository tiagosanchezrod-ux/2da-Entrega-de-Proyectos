-- Pregunta: ¿Qué donantes registrados nunca han entregado una recepción?
-- Algebra: sin_entregas := π id_donante (donantes) − π id_donante (recepciones)
--          Resultado := π id_donante, nombre_donante (donantes ⋈ sin_entregas)
WITH sin_entregas AS (
    SELECT id_donante FROM donantes
    EXCEPT
    SELECT id_donante FROM recepciones
)
SELECT id_donante, nombre_donante
FROM donantes NATURAL JOIN sin_entregas
ORDER BY id_donante;
