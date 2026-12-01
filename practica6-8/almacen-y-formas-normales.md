\# Ejercicio 1.4. El almacén asignado frente a las formas normales



\## Forma normal de cada dimensión



| Dimensión | Claves candidatas | Forma normal | Justificación |

|---|---|---|---|

| dim\_tiempo | id\_tiempo; fecha; (anio, mes, dia) | 1FN | bimestre depende de mes, que es solo una parte de la clave (anio, mes, dia). |

| dim\_ubicacion | id\_ubicacion; (alcaldia, colonia) | FNBC | Latitud y longitud dependen de la ubicación completa. La colonia sola no determina la alcaldía. |

| dim\_indice\_des | id\_indice\_des; indice\_des | FNBC | Los dos atributos que determinan a otro son claves. |



\## Evidencia



Estructura de las dimensiones

```

\\d dim\_tiempo

\\d dim\_ubicacion

\\d dim\_indice\_des

```

!\[dim\_tiempo](evidencias/tiempo.png)

!\[dim\_ubicacion](evidencias/ubicacion.png)

!\[dim\_indice\_des](evidencias/indice.png)



Cada mes tiene un solo bimestre

```sql

SELECT mes, COUNT(DISTINCT bimestre), COUNT(\*) AS filas FROM dim\_tiempo GROUP BY mes ORDER BY mes;

```

!\[Consulta A](evidencias/consulta\_a.png)



La colonia no determina la alcaldía

```sql

SELECT colonia, COUNT(DISTINCT alcaldia) FROM dim\_ubicacion GROUP BY colonia HAVING COUNT(DISTINCT alcaldia) > 1;

```

!\[Consulta B](evidencias/consulta\_b.png)



El par alcaldía y colonia identifica cada fila

```sql

SELECT COUNT(\*), COUNT(DISTINCT (alcaldia, colonia)) FROM dim\_ubicacion;

```

!\[Consulta C](evidencias/consulta\_c.png)



\## Dependencia transitiva que se conserva

id\_tiempo → mes → bimestre



Cada identificador de tiempo determina un mes, y por regla del calendario cada mes pertenece a un solo bimestre. Por eso bimestre depende de la llave primaria a través de mes.



\## Qué gana el almacén al conservarla

Permite agrupar por bimestre sin reunir otra tabla ni recalcularlo en cada consulta. Esto se usa para comparar el consumo de agua con el clima. El costo es que el bimestre se repite en muchos días y podría quedar inconsistente si se modifica solo una fila.



\## Cuándo conviene desnormalizar y qué vigilar

Conviene cuando hay muchas lecturas, pocas escrituras y se quieren evitar reuniones o cálculos repetidos. En el proyecto propio habría que vigilar que los datos repetidos no se contradigan, cargarlos desde una sola fuente y validarlos con restricciones o consultas de verificación.

