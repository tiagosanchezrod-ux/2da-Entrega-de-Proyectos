-- Pregunta: ¿Qué folios pesan más de 10 kg y además siguen en desensamble?
-- Algebra: π folio (σ peso_kg > 10 (recepciones)) ∩ π folio (σ estado = 'En Desensamble' (recepciones))
SELECT folio FROM recepciones WHERE peso_kg > 10
INTERSECT
SELECT folio FROM recepciones WHERE estado = 'En Desensamble'
ORDER BY folio;
