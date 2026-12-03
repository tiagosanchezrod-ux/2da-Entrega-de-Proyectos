-- Pregunta: ¿Qué folios son de recepciones pesadas (más de 100 kg) o ya clasificadas?
-- Algebra: π folio (σ peso_kg > 100 (recepciones)) ∪ π folio (σ estado = 'Clasificado' (recepciones))
-- Compatibilidad de unión: las dos relaciones tienen un solo atributo, folio, del mismo dominio.
SELECT folio FROM recepciones WHERE peso_kg > 100
UNION
SELECT folio FROM recepciones WHERE estado = 'Clasificado'
ORDER BY folio;
