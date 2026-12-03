-- Pregunta: ¿Qué combinaciones distintas de tipo de aparato y estado existen?
-- Algebra: π tipo_aparato, estado (recepciones)
SELECT DISTINCT tipo_aparato, estado FROM recepciones ORDER BY tipo_aparato, estado;
