# Ejercicio 2.3. El álgebra del proyecto asignado | Data Warehouse de consumo de agua de la CDMX 
 
## Consulta 1. Consumo por alcaldía
 
**Pregunta:** ¿Cuántos registros, cuánto consumo total y qué consumo promedio tiene cada alcaldía?
 
**Expresión en álgebra relacional:**
 
```text
R1 := fact_consumo_agua ⋈ dim_ubicacion
R2 := γ alcaldia; COUNT(*)→registros, SUM(consumo_total)→consumo_total, AVG(consumo_prom)→prom (R1)
Resultado := τ consumo_total DESC (R2)
```
 
**Árbol de operadores:**
 
```text
τ consumo_total DESC
└── γ alcaldia; COUNT(*), SUM(consumo_total), AVG(consumo_prom)
    └── ⋈ id_ubicacion
        ├── fact_consumo_agua
        └── dim_ubicacion
```
 
**Operador que hace el trabajo pesado:** γ. La reunión se resuelve con la llave foránea, pero la agrupación tiene que recorrer las 70,886 filas de hechos para formar 16 grupos.
 
**SQL:**
 
```sql
SELECT u.alcaldia, COUNT(*) AS registros, SUM(f.consumo_total) AS consumo_total,
       ROUND(AVG(f.consumo_prom), 2) AS prom
FROM fact_consumo_agua f
JOIN dim_ubicacion u USING (id_ubicacion)
GROUP BY u.alcaldia
ORDER BY consumo_total DESC;
```
 
**Resultado (primeras 5 de 16 filas):**
![Consulta 1](./img/consumoalc.png)

## Consulta 2. Consumo por colonia y bimestre
 
**Pregunta:** ¿Cuánto consumo total tiene cada colonia en cada bimestre? (Es la consulta más pesada que ejecuta el dashboard.)
 
**Expresión en álgebra relacional:**
 
```text
R1 := fact_consumo_agua ⋈ dim_ubicacion
R2 := R1 ⋈ dim_tiempo
Resultado := γ alcaldia, colonia, anio, bimestre; SUM(consumo_total)→total (R2)
```
 
**Árbol de operadores:**
 
```text
γ alcaldia, colonia, anio, bimestre; SUM(consumo_total)
└── ⋈ id_tiempo
    ├── ⋈ id_ubicacion
    │   ├── fact_consumo_agua
    │   └── dim_ubicacion
    └── dim_tiempo
```
 
**Operador que hace el trabajo pesado:** γ. Agrupa las 70,886 filas reunidas en 4,651 grupos (colonia por bimestre), frente a los 16 de la consulta 1. Por eso es la más lenta del dashboard.
 
**SQL:**
 
```sql
SELECT u.alcaldia, u.colonia, t.anio, t.bimestre, SUM(f.consumo_total) AS total
FROM fact_consumo_agua f
JOIN dim_ubicacion u USING (id_ubicacion)
JOIN dim_tiempo t USING (id_tiempo)
GROUP BY u.alcaldia, u.colonia, t.anio, t.bimestre
ORDER BY total DESC;
```

**Resultado:** 4,651 grupos:
![Consulta 2](./img/consumoalcbim.png)

## Consulta 3. Clima contra consumo por bimestre
 
**Pregunta:** ¿Cómo se relaciona el consumo de agua de cada bimestre con la temperatura y la lluvia?
 
**Expresión en álgebra relacional** (simplificada a temperatura promedio y lluvia; los conteos de días de calor y de frío son otra agrupación con una selección σ temp_maxima ≥ 28 y σ temp_minima ≤ 10):
 
```text
Clima := γ anio, bimestre; AVG(temp_promedio)→temp_promedio, SUM(lluvia_total)→total_lluvia (fact_clima ⋈ dim_tiempo)
Agua  := γ anio, bimestre; SUM(consumo_total)→total_agua (fact_consumo_agua ⋈ dim_tiempo)
Resultado := τ anio, bimestre (Agua ⋈ Clima)
```
 
**Árbol de operadores:**
 
```text
τ anio, bimestre
└── ⋈ anio, bimestre
    ├── γ anio, bimestre; SUM(consumo_total)
    │   └── ⋈ id_tiempo
    │       ├── fact_consumo_agua
    │       └── dim_tiempo
    └── γ anio, bimestre; AVG(temp_promedio), SUM(lluvia_total)
        └── ⋈ id_tiempo
            ├── fact_clima
            └── dim_tiempo
```
 
**Operador que hace el trabajo pesado:** γ de la rama del agua, que agrupa las 70,886 filas de consumo. La reunión de la raíz solo une dos resultados de 3 filas cada uno, por eso es barata.
 
**SQL** (`warehouse/scripts/consulta.sql`):
 
```sql
WITH ClimaBimestral AS (
    SELECT t.anio, t.bimestre,
           ROUND(AVG(fc.temp_promedio), 2) AS temp_promedio,
           COUNT(CASE WHEN fc.temp_maxima >= 28 THEN 1 END) AS dias_ola_calor,
           COUNT(CASE WHEN fc.temp_minima <= 10 THEN 1 END) AS dias_frio,
           SUM(fc.lluvia_total) AS total_lluvia
    FROM fact_clima fc
    JOIN dim_tiempo t ON fc.id_tiempo = t.id_tiempo
    GROUP BY t.anio, t.bimestre
),
AguaBimestral AS (
    SELECT t.anio, t.bimestre, SUM(fca.consumo_total) AS total_agua
    FROM fact_consumo_agua fca
    JOIN dim_tiempo t ON fca.id_tiempo = t.id_tiempo
    GROUP BY t.anio, t.bimestre
)
SELECT a.anio, a.bimestre, a.total_agua, c.temp_promedio,
       c.dias_ola_calor, c.dias_frio, c.total_lluvia
FROM AguaBimestral a
JOIN ClimaBimestral c ON a.anio = c.anio AND a.bimestre = c.bimestre
ORDER BY a.anio, a.bimestre;
```
**Resultado:**
![Consulta 3](./img/climbim.png)
 
