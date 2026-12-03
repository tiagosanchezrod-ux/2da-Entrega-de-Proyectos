-- Pregunta: ¿Qué donantes han tenido recepciones en TODOS los estados que existen?
-- Algebra: cumplen := π id_donante, estado (recepciones) ÷ π estado (recepciones)
--          Resultado := π id_donante, nombre_donante (donantes ⋈ cumplen)
WITH cumplen AS (
    SELECT d.id_donante
    FROM donantes d
    WHERE NOT EXISTS (
        SELECT estado FROM recepciones
        EXCEPT
        SELECT r.estado FROM recepciones r WHERE r.id_donante = d.id_donante
    )
)
SELECT id_donante, nombre_donante
FROM donantes NATURAL JOIN cumplen
ORDER BY id_donante;
