-- Pregunta: ¿Cuántas recepciones hay en cada estado y cuál es su peso promedio?
-- Algebra: γ estado; COUNT(id_recepcion) → total, AVG(peso_kg) → peso_promedio_kg (recepciones)
-- (ROUND solo da formato a la salida.)
SELECT estado,
       COUNT(id_recepcion) AS total,
       ROUND(AVG(peso_kg), 2) AS peso_promedio_kg
FROM recepciones
GROUP BY estado
ORDER BY estado;
