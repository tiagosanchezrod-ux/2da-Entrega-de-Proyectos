# Ejercicio 1.4. El almacén asignado frente a las formas normales

## Forma normal de cada dimensión

| Dimensión | Claves candidatas | Forma normal | Justificación |
|---|---|---|---|
| dim_tiempo | id_tiempo; fecha; (anio, mes, dia) | 1FN | bimestre depende de mes, que es solo una parte de la clave (anio, mes, dia). |
| dim_ubicacion | id_ubicacion; (alcaldia, colonia) | FNBC | Latitud y longitud dependen de la ubicación completa. La colonia sola no determina la alcaldía. |
| dim_indice_des | id_indice_des; indice_des | FNBC | Los dos atributos que determinan a otro son claves. |

## Evidencia

### Estructura de las dimensiones

```
\d dim_tiempo
\d dim_ubicacion
\d dim_indice_des
```

![dim_tiempo](evidencias/tiempo.png)

![dim_ubicacion](evidencias/ubicacion.png)

![dim_indice_des](evidencias/indice.png)

### Cada mes tiene un solo bimestre

```sql
SELECT mes, COUNT(DISTINCT bimestre), COUNT(*) AS filas FROM dim_tiempo GROUP BY mes ORDER BY mes;
```

![Consulta A](evidencias/consulta_a.png)

### La colonia no determina la alcaldía

```sql
SELECT colonia, COUNT(DISTINCT alcaldia) FROM dim_ubicacion GROUP BY colonia HAVING COUNT(DISTINCT alcaldia) > 1;
```

![Consulta B](evidencias/consulta_b.png)

![Consulta B, final](evidencias/consulta_b2.png)

### El par alcaldía y colonia identifica cada fila

```sql
SELECT COUNT(*), COUNT(DISTINCT (alcaldia, colonia)) FROM dim_ubicacion;
```

![Consulta C](evidencias/consulta_c.png)

## Dependencia transitiva que se conserva

id_tiempo → mes → bimestre

Cada identificador de tiempo determina un mes, y por regla del calendario cada mes pertenece a un solo bimestre. Por eso bimestre depende de la llave primaria a través de mes.

## Qué gana el almacén al conservarla

Permite agrupar por bimestre sin reunir otra tabla ni recalcularlo en cada consulta. Esto se usa para comparar el consumo de agua con el clima. El costo es que el bimestre se repite en muchos días y podría quedar inconsistente si se modifica solo una fila.

## Cuándo conviene desnormalizar y qué vigilar

Conviene cuando hay muchas lecturas, pocas escrituras y se quieren evitar reuniones o cálculos repetidos. En el proyecto propio habría que vigilar que los datos repetidos no se contradigan, cargarlos desde una sola fuente y validarlos con restricciones o consultas de verificación.
