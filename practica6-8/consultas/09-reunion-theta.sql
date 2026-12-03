-- Pregunta: ¿Qué pares de recepciones del mismo donante cumplen que la primera pesa más que la segunda?
-- Algebra: π a.folio, b.folio, a.peso_kg, b.peso_kg (ρ a (recepciones) ⋈ a.id_donante = b.id_donante and a.peso_kg > b.peso_kg ρ b (recepciones))
SELECT a.folio AS folio_mayor, b.folio AS folio_menor,
       a.peso_kg AS peso_mayor, b.peso_kg AS peso_menor
FROM recepciones a
JOIN recepciones b ON a.id_donante = b.id_donante AND a.peso_kg > b.peso_kg
ORDER BY a.folio, b.folio;
