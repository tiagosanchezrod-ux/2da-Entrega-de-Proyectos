-- Pregunta: ¿Cuántas recepciones y cuántos kg ha entregado cada tipo de donante?
-- Algebra: γ tipo_donante; COUNT(id_recepcion) → total_recepciones, SUM(peso_kg) → peso_total_kg (donantes ⋈ recepciones)
SELECT tipo_donante,
       COUNT(id_recepcion) AS total_recepciones,
       SUM(peso_kg) AS peso_total_kg
FROM donantes NATURAL JOIN recepciones
GROUP BY tipo_donante
ORDER BY tipo_donante;
