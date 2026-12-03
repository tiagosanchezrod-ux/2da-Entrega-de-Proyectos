-- Pregunta: ¿Folio, aparato y peso de las recepciones de más de 20 kg que siguen en desensamble?
-- Algebra: π folio, tipo_aparato, peso_kg (σ peso_kg > 20 and estado = 'En Desensamble' (recepciones))
SELECT folio, tipo_aparato, peso_kg
FROM recepciones
WHERE peso_kg > 20 AND estado = 'En Desensamble'
ORDER BY folio;
