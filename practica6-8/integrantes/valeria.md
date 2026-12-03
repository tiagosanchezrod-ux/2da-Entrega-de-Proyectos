# Trabajo Individual — Prácticas 6, 7 y 8
- **Integrante:** Valeria
- **Proyecto:** EcoTrace (Gestión y Trazabilidad de Residuos Electrónicos)
---

## 1. Consultas propias en Álgebra Relacional y SQL

### Consulta 1: Recepciones pesadas provenientes de empresas donantes
- **Pregunta:** ¿Qué folios, tipos de aparatos y nombres de empresa corresponden a recepciones de donantes de tipo `'DONANTE_EMPRESA'` con un peso mayor o igual a 100 kg?
- **Expresión en Álgebra Relacional:**
  `π folio, tipo_aparato, nombre_donante ( σ tipo_donante = 'DONANTE_EMPRESA' ∧ peso_kg ≥ 100 ( donantes ⋈ recepciones ) )`
- **Sintaxis en RelaX:**
  `pi folio, tipo_aparato, nombre_donante (sigma tipo_donante = 'DONANTE_EMPRESA' and peso_kg >= 100 (donantes join recepciones))`
- **Evidencia en RelaX:**
  ![Consulta 1 RelaX](./v_evidencias/1consulta.png)
- **Consulta SQL equivalente:**
  ```sql
  SELECT DISTINCT r.folio, r.tipo_aparato, d.nombre_donante
  FROM donantes d
  JOIN recepciones r ON d.id_donante = r.id_donante
  WHERE d.tipo_donante = 'DONANTE_EMPRESA'
    AND r.peso_kg >= 100;
  ```

---

### Consulta 2: Resumen de peso y conteo de equipos clasificados por responsable
- **Pregunta:** ¿Cuál es el peso total en kilogramos y la cantidad de recepciones que ha procesado cada responsable de almacén en equipos que ya tienen estado `'Clasificado'`?
- **Expresión en Álgebra Relacional:**
  `γ responsable_almacen; SUM(peso_kg) → peso_total_kg, COUNT(id_recepcion) → total_recepciones ( σ estado = 'Clasificado' ( recepciones ) )`
- **Sintaxis en RelaX:**
  `gamma responsable_almacen; sum(peso_kg)->peso_total_kg, count(id_recepcion)->total_recepciones (sigma estado = 'Clasificado' (recepciones))`
- **Evidencia en RelaX:**
  ![Consulta 2 RelaX](./v_evidencias/2consulta.png)
- **Consulta SQL equivalente:**
  ```sql
  SELECT responsable_almacen,
         SUM(peso_kg) AS peso_total_kg,
         COUNT(id_recepcion) AS total_recepciones
  FROM recepciones
  WHERE estado = 'Clasificado'
  GROUP BY responsable_almacen;
  ```

---

### Consulta 3: Responsables que han atendido todos los tipos de donante (División)
- **Pregunta:** ¿Qué responsables de almacén han recibido equipos tanto de donantes de tipo `'DONANTE_EMPRESA'` como de `'DONANTE_PARTICULAR'`?
- **Expresión en Álgebra Relacional:**
  `π responsable_almacen, tipo_donante ( recepciones ⋈ donantes ) ÷ π tipo_donante ( donantes )`
- **Sintaxis en RelaX:**
  `pi responsable_almacen, tipo_donante (recepciones join donantes) / pi tipo_donante (donantes)`
- **Evidencia en RelaX:**
  ![Consulta 3 RelaX](./v_evidencias/3consultaa.png)

- **Consulta SQL equivalente:**
  ```sql
  SELECT DISTINCT r.responsable_almacen
  FROM recepciones r
  WHERE NOT EXISTS (
      SELECT tipo_donante FROM donantes
      EXCEPT
      SELECT d.tipo_donante
      FROM recepciones r2
      JOIN donantes d ON d.id_donante = r2.id_donante
      WHERE r2.responsable_almacen = r.responsable_almacen
  );
  ```

---

## 2. Explicación de la descomposición de la Parte 1

En la Parte 1 partimos de la tabla plana `recepciones_planas`, con una fila por recepción y la clave `folio`. En cada fila se repetían los datos del donante (`tipo_donante` y `nombre_donante`) junto con los datos propios de la entrega (`fecha_recepcion`, `tipo_aparato`, `peso_kg`, `responsable_almacen` y `estado`).

Esa tabla mezclaba dos entidades distintas, el donante y la recepción, y eso causaba tres anomalías:

1. **Inserción:** no se podía registrar a un donante que todavía no había entregado nada. Por eso, en la base normalizada pudimos agregar donantes sin recepciones (migración 004).
2. **Actualización:** si un donante cambiaba de nombre, había que corregirlo en todas sus recepciones; si una fila se olvidaba, los datos quedaban contradictorios.
3. **Borrado:** al eliminar la única recepción de un donante, se perdía toda la información de ese donante.

Para corregirlo descompusimos la relación en dos tablas:
- `donantes(id_donante, tipo_donante, nombre_donante)`
- `recepciones(id_recepcion, folio, fecha_recepcion, id_donante, tipo_aparato, peso_kg, responsable_almacen, estado)`

La identidad del donante es el par (`tipo_donante`, `nombre_donante`), que se declaró único, y le asignamos la clave `id_donante`. Las dos tablas comparten únicamente `id_donante`, que es clave de `donantes`; por la prueba de los atributos comunes, la descomposición tiene **reunión sin pérdida**. Además, la migración 003 lo comprueba con los datos: reconstruye `donantes ⋈ recepciones` y verifica con EXCEPT, en ambos sentidos, que se obtienen exactamente las filas originales antes de eliminar la tabla plana. Las dependencias se conservan: `id_donante → tipo_donante, nombre_donante` queda en `donantes`, y `id_recepcion → todos los atributos de la recepción` queda en `recepciones`.
