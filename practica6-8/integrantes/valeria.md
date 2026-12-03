
- **Integrante:** Valeria [Tus Apellidos]
- **Proyecto:** EcoTrace (Gestión y Trazabilidad de Residuos Electrónicos)

---

## 1. Consultas propias en Álgebra Relacional y SQL

### Consulta 1: Recepciones pesadas provenientes de empresas donantes
- **Pregunta:** ¿Qué folios, tipos de aparatos y nombres de empresa corresponden a recepciones de donantes de tipo `'DONANTE_EMPRESA'` con un peso mayor o igual a 100 kg?
- **Expresión en Álgebra Relacional:**
  $$\pi_{\text{folio, tipo\_aparato, nombre\_donante}}\left(\sigma_{\text{tipo\_donante} = \text{'DONANTE\_EMPRESA'} \land \text{peso\_kg} \ge 100}(\text{donantes} \bowtie \text{recepciones})\right)$$
  *(Sintaxis RelaX: `pi folio, tipo_aparato, nombre_donante (sigma tipo_donante = 'DONANTE_EMPRESA' and peso_kg >= 100 (donantes join recepciones))`)*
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
  $${}_{\text{responsable\_almacen}}\gamma_{\text{SUM}(\text{peso\_kg}) \to \text{peso\_total\_kg},\ \text{COUNT}(\text{id\_recepcion}) \to \text{total\_recepciones}}\left(\sigma_{\text{estado} = \text{'Clasificado'}}(\text{recepciones})\right)$$
  *(Sintaxis RelaX: `gamma responsable_almacen; sum(peso_kg)->peso_total_kg, count(id_recepcion)->total_recepciones (sigma estado = 'Clasificado' (recepciones))`)*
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

### Consulta 3: Donantes registrados sin entregas (Reunión Externa Izquierda)
- **Pregunta:** ¿Qué donantes dados de alta en el sistema aún no tienen ninguna recepción de aparatos registrada?
- **Expresión en Álgebra Relacional:**
  $$\pi_{\text{id\_donante, nombre\_donante, tipo\_donante}}\left(\sigma_{\text{id\_recepcion} = \text{null}}(\text{donantes} \ltimes_{\text{ext}} \text{recepciones})\right)$$
  *(Sintaxis RelaX: `pi id_donante, nombre_donante, tipo_donante (sigma id_recepcion = null (donantes left join recepciones))`)*
- **Evidencia en RelaX:**
![Consulta 3 RelaX](./v_evidencias/3consulta.png)


- **Consulta SQL equivalente:**
  ```sql
  SELECT d.id_donante, d.nombre_donante, d.tipo_donante
  FROM donantes d
  LEFT JOIN recepciones r ON d.id_donante = r.id_donante
  WHERE r.id_recepcion IS NULL;
  ```

---

## 2. Explicación de la descomposición de la Parte 1

En la Parte 1 partimos de una tabla plana desnormalizada (`tabla_plana`) donde en cada renglón de recepción se repetían los atributos del donante (`tipo_donante` y `nombre_donante`) junto con los datos propios de la entrega (`folio`, `fecha_recepcion`, `tipo_aparato`, `peso_kg`, `responsable_almacen` y `estado`).

Esta estructura no seguia la **Tercera Forma Normal (3FN)** porque existía una **dependencia transitiva**: la clave primaria de la recepción (`id_recepcion`) determinaba al donante (`id_donante`), y a su vez `id_donante` determinaba funcionalmente su nombre y su tipo ($\text{id\_recepcion} \to \text{id\_donante} \to \{\text{nombre\_donante, tipo\_donante}\}$). Como consecuencia, el diseño le psaban tres anomalías:

1. **Anomalía de inserción:** No era posible registrar a un donante nuevo en el catálogo si todavía no entregaba ningún aparato electrónico.
2. **Anomalía de actualización:** Si una empresa o particular cambiaba de nombre, había que actualizar múltiples filas de recepciones; si una fila quedaba sin modificar, se generaba inconsistencia de datos.
3. **Anomalía de borrado:** Al eliminar la única recepción de un donante, se perdía por completo toda la información de ese donante en la base de datos.

Para llevar el esquema a **3FN y Forma Normal de Boyce-Codd (BCNF)**, descompusimos la relación original en dos tablas:
- `donantes(id_donante, tipo_donante, nombre_donante)`
- `recepciones(id_recepcion, folio, fecha_recepcion, id_donante, tipo_aparato, peso_kg, responsable_almacen, estado)`

El atributo común entre ambas tablas es `id_donante`, el cual actúa como **clave primaria** en `donantes` ($\text{id\_donante} \to \text{tipo\_donante, nombre\_donante}$). De acuerdo con la prueba de los atributos comunes, como `id_donante` es superclave en `donantes`, la reunión natural (`donantes ⋈ recepciones`) garantiza una **reunión sin pérdida (lossless join)** y preserva todas las dependencias funcionales del dominio sin generar tuplas ni redundancia.