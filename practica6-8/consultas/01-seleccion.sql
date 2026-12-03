-- Pregunta: ¿Qué recepciones ya están clasificadas?
-- Algebra: σ estado = 'Clasificado' (recepciones)
SELECT * FROM recepciones WHERE estado = 'Clasificado' ORDER BY id_recepcion;
