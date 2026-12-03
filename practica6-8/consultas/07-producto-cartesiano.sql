-- Pregunta: ¿Cuántas filas produce combinar todos los donantes con todas las recepciones, y cuántas tienen sentido?
-- Algebra: filas_producto := γ ; COUNT(*) (donantes × recepciones)
--          filas_con_sentido := γ ; COUNT(*) (σ donantes.id_donante = recepciones.id_donante (donantes × recepciones))
-- Por qué casi no se usa solo: de todas las combinaciones, solo las que coinciden en id_donante son reales; eso es la reunión.
SELECT COUNT(*) AS filas_producto,
       COUNT(*) FILTER (WHERE d.id_donante = r.id_donante) AS filas_con_sentido
FROM donantes d CROSS JOIN recepciones r;
