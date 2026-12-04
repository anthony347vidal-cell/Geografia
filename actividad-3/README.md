# Actividad 3 · El territorio en datos — Entrega individual

## Identificación

- **Grupo:** Grupo 05
- **Integrantes del equipo (Grupo 05):**
  - Vidal Sinisterra Antony Yesid
  - Valencia Portocarrero Dylan Enrique
  - Ruiz Hinestroza Paola Andrea
  - Celorio Garces David Ferney
  - Jorge Adrian Díaz Rentería

## Script SQL de la entrega

- [actividad-3.sql](./actividad-3.sql)

El script sigue el orden obligatorio de la guía:

1. **Fase 1 (Carga original):** Preguntas 1 a 4.
2. **Fase 2 (Preparación común):** Pasos C1 a C9.
3. **Fase 3 (Análisis posterior):** Preguntas 5 y 6.
4. **Fase 4 (Mantenimiento):** Preguntas 7 a 9, con comprobaciones antes y después.

---

# Fase 1 · Consultas sobre la carga original

## Pregunta 1

Ciudades cuyo nombre comienza por «San» o «Santa».

```sql
SELECT
    id_ciudad,
    id_departamento,
    codigo_divipola,
    nombre
FROM ciudad
WHERE
    nombre LIKE 'San%'
    OR nombre LIKE 'Santa%'
ORDER BY nombre;
```

![Pregunta 1](./evidencias/pregunta-01.png)

## Pregunta 2

Ciudades registradas de Chocó, Valle del Cauca, Cauca y Nariño, con su departamento y país.

```sql
SELECT
    c.nombre AS ciudad,
    c.codigo_divipola,
    d.nombre AS departamento,
    p.nombre AS pais
FROM
    ciudad c
    INNER JOIN departamento d ON c.id_departamento = d.id_departamento
    INNER JOIN pais p ON d.id_pais = p.id_pais
WHERE
    p.codigo_iso2 = 'CO'
    AND d.nombre IN (
        'Chocó',
        'Valle del Cauca',
        'Cauca',
        'Nariño'
    )
ORDER BY d.nombre, c.nombre;
```

![Pregunta 2](./evidencias/pregunta-02.png)

## Pregunta 3

Divisiones administrativas de Perú y Ecuador y el nombre de sus ciudades, cuando existan.

```sql
SELECT
    p.nombre AS pais,
    d.codigo_iso3166_2,
    d.nombre AS division_administrativa,
    d.tipo,
    c.nombre AS ciudad
FROM
    pais p
    INNER JOIN departamento d ON p.id_pais = d.id_pais
    LEFT JOIN ciudad c ON d.id_departamento = c.id_departamento
WHERE
    p.codigo_iso2 IN ('PE', 'EC')
ORDER BY p.nombre, d.nombre, c.nombre;
```

![Pregunta 3](./evidencias/pregunta-03.png)

## Pregunta 4

Cantidad total de registros de cada una de las cuatro tablas.

```sql
SELECT 'continente' AS tabla, COUNT(*) AS total_registros
FROM continente
UNION ALL
SELECT 'pais' AS tabla, COUNT(*) AS total_registros
FROM pais
UNION ALL
SELECT 'departamento' AS tabla, COUNT(*) AS total_registros
FROM departamento
UNION ALL
SELECT 'ciudad' AS tabla, COUNT(*) AS total_registros
FROM ciudad;
```

![Pregunta 4](./evidencias/pregunta-04.png)

---

# Fase 2 · Preparación común (Pasos C1 a C9)

## Paso C1

Agregar `poblacion` (entero >= 0, permite `NULL`) a `ciudad`.

```sql
ALTER TABLE ciudad
ADD COLUMN poblacion INT UNSIGNED DEFAULT NULL,
ADD CONSTRAINT chk_ciudad_poblacion CHECK (poblacion >= 0);

-- Comprobación C1
DESCRIBE ciudad;

SHOW CREATE TABLE ciudad;
```

![Paso C1](./evidencias/paso-c1.png)

## Paso C2

Agregar `superficie_km2` (2 decimales, mayor que 0 o `NULL`) a `ciudad`.

```sql
ALTER TABLE ciudad
ADD COLUMN superficie_km2 DECIMAL(10, 2) DEFAULT NULL,
ADD CONSTRAINT chk_ciudad_superficie CHECK (superficie_km2 > 0);

-- Comprobación C2
DESCRIBE ciudad;

SHOW CREATE TABLE ciudad;
```

![Paso C2](./evidencias/paso-c2.png)

## Paso C3

Agregar `activo` (`BOOLEAN NOT NULL DEFAULT TRUE`) a `ciudad`.

```sql
ALTER TABLE ciudad ADD COLUMN activo BOOLEAN NOT NULL DEFAULT TRUE;

-- Comprobación C3
DESCRIBE ciudad;

SELECT id_ciudad, nombre, activo FROM ciudad LIMIT 10;
```

![Paso C3](./evidencias/paso-c3.png)

## Paso C4

Agregar `anio_referencia` (permite `NULL`) a `ciudad`.

```sql
ALTER TABLE ciudad
ADD COLUMN anio_referencia SMALLINT UNSIGNED DEFAULT NULL;

-- Comprobación C4
DESCRIBE ciudad;
```

![Paso C4](./evidencias/paso-c4.png)

## Paso C5

Ampliar `nombre` a `VARCHAR(200) NOT NULL` en `ciudad`.

```sql
ALTER TABLE ciudad MODIFY COLUMN nombre VARCHAR(200) NOT NULL;

-- Comprobación C5
DESCRIBE ciudad;

SHOW CREATE TABLE ciudad;
```

![Paso C5](./evidencias/paso-c5.png)

## Paso C6

Agregar y eliminar la columna temporal `observaciones` en `departamento`, con comprobación antes y después.

```sql
ALTER TABLE departamento
ADD COLUMN observaciones VARCHAR(250) DEFAULT NULL;

-- Comprobación C6 (antes de eliminar)
DESCRIBE departamento;

ALTER TABLE departamento DROP COLUMN observaciones;

-- Comprobación C6 (después de eliminar)
DESCRIBE departamento;

SELECT COUNT(*) AS total_departamentos FROM departamento;
```

![Paso C6](./evidencias/paso-c6.png)

## Paso C7

Actualizar población, superficie y año de referencia 2026 de las 10 ciudades indicadas.

```sql
UPDATE ciudad
SET
    poblacion = CASE codigo_divipola
        WHEN '05001' THEN 2500000
        WHEN '05088' THEN 550000
        WHEN '76001' THEN 2200000
        WHEN '76109' THEN 310000
        WHEN '76520' THEN 350000
        WHEN '76834' THEN 210000
        WHEN '27001' THEN 130000
        WHEN '19001' THEN 320000
        WHEN '52001' THEN 400000
        WHEN '52356' THEN 115000
    END,
    superficie_km2 = CASE codigo_divipola
        WHEN '05001' THEN 380.00
        WHEN '05088' THEN 150.00
        WHEN '76001' THEN 560.00
        WHEN '76109' THEN 6078.00
        WHEN '76520' THEN 1160.00
        WHEN '76834' THEN 910.00
        WHEN '27001' THEN 3300.00
        WHEN '19001' THEN 512.00
        WHEN '52001' THEN 1100.00
        WHEN '52356' THEN 1700.00
    END,
    anio_referencia = 2026
WHERE
    codigo_divipola IN (
        '05001',
        '05088',
        '76001',
        '76109',
        '76520',
        '76834',
        '27001',
        '19001',
        '52001',
        '52356'
    );

-- Comprobación C7
SELECT
    codigo_divipola,
    nombre,
    poblacion,
    superficie_km2,
    anio_referencia,
    activo
FROM ciudad
WHERE
    codigo_divipola IN (
        '05001',
        '05088',
        '76001',
        '76109',
        '76520',
        '76834',
        '27001',
        '19001',
        '52001',
        '52356'
    )
ORDER BY codigo_divipola;
```

![Paso C7](./evidencias/paso-c7.png)

## Paso C8

Insertar «Zona de Pruebas» (`CO-ZPR`) en `departamento`.

```sql
INSERT INTO
    departamento (
        id_pais,
        codigo_iso3166_2,
        codigo_local,
        nombre,
        tipo
    )
VALUES (
        (
            SELECT id_pais
            FROM pais
            WHERE
                codigo_iso2 = 'CO'
        ),
        'CO-ZPR',
        NULL,
        'Zona de Pruebas',
        'Zona experimental'
    );

-- Comprobación C8
SELECT d.id_departamento, p.nombre AS pais, d.codigo_iso3166_2, d.codigo_local, d.nombre, d.tipo
FROM departamento d
    INNER JOIN pais p ON d.id_pais = p.id_pais
WHERE
    d.codigo_iso3166_2 = 'CO-ZPR';
```

![Paso C8](./evidencias/paso-c8.png)

## Paso C9

Insertar «Puerto Laboratorio» y «Villa Ensayo» en `ciudad`, asociadas a la Zona de Pruebas.

```sql
INSERT INTO
    ciudad (
        id_departamento,
        codigo_divipola,
        nombre,
        poblacion,
        superficie_km2,
        anio_referencia
    )
VALUES (
        (
            SELECT id_departamento
            FROM departamento
            WHERE
                codigo_iso3166_2 = 'CO-ZPR'
        ),
        NULL,
        'Puerto Laboratorio',
        12000,
        40.00,
        2026
    ),
    (
        (
            SELECT id_departamento
            FROM departamento
            WHERE
                codigo_iso3166_2 = 'CO-ZPR'
        ),
        NULL,
        'Villa Ensayo',
        8000,
        25.00,
        2026
    );

-- Comprobación C9
SELECT c.id_ciudad, d.nombre AS departamento, c.codigo_divipola, c.nombre, c.poblacion, c.superficie_km2, c.anio_referencia, c.activo
FROM ciudad c
    INNER JOIN departamento d ON c.id_departamento = d.id_departamento
WHERE
    d.codigo_iso3166_2 = 'CO-ZPR'
ORDER BY c.nombre;
```

![Paso C9](./evidencias/paso-c9.png)

---

# Fase 3 · Consultas de análisis después de la preparación común

## Pregunta 5

Ciudad o ciudades con la mayor población conocida, incluyendo empates.

```sql
SELECT c.nombre AS ciudad, c.poblacion, d.nombre AS departamento
FROM ciudad c
    INNER JOIN departamento d ON c.id_departamento = d.id_departamento
WHERE
    c.poblacion = (
        SELECT MAX(poblacion)
        FROM ciudad
        WHERE
            poblacion IS NOT NULL
    );
```

![Pregunta 5](./evidencias/pregunta-05.png)

## Pregunta 6

Departamentos colombianos con total de ciudades, ciudades con población conocida y porcentaje de cobertura.

```sql
SELECT
    d.codigo_iso3166_2,
    d.nombre AS departamento,
    COUNT(c.id_ciudad) AS total_ciudades,
    COUNT(c.poblacion) AS ciudades_poblacion_conocida,
    CASE
        WHEN COUNT(c.id_ciudad) = 0 THEN 'No aplicable'
        ELSE CONCAT(
            ROUND(
                COUNT(c.poblacion) * 100.0 / COUNT(c.id_ciudad),
                2
            ),
            ' %'
        )
    END AS cobertura_poblacion
FROM
    departamento d
    INNER JOIN pais p ON d.id_pais = p.id_pais
    LEFT JOIN ciudad c ON d.id_departamento = c.id_departamento
WHERE
    p.codigo_iso2 = 'CO'
GROUP BY
    d.id_departamento,
    d.codigo_iso3166_2,
    d.nombre
ORDER BY d.nombre;
```

![Pregunta 6](./evidencias/pregunta-06.png)

---

# Fase 4 · Operaciones de mantenimiento

## Pregunta 7

Renombrar «Villa Ensayo» a «Villa Experimental» conservando el mismo registro (comprobación antes y después).

```sql
-- Comprobación antes (Pregunta 7)
SELECT
    id_ciudad,
    id_departamento,
    codigo_divipola,
    nombre,
    poblacion,
    superficie_km2,
    activo,
    anio_referencia
FROM ciudad
WHERE
    nombre = 'Villa Ensayo';

UPDATE ciudad
SET
    nombre = 'Villa Experimental'
WHERE
    nombre = 'Villa Ensayo'
    AND id_departamento = (
        SELECT id_departamento
        FROM departamento
        WHERE
            codigo_iso3166_2 = 'CO-ZPR'
    );

-- Comprobación después (Pregunta 7)
SELECT
    id_ciudad,
    id_departamento,
    codigo_divipola,
    nombre,
    poblacion,
    superficie_km2,
    activo,
    anio_referencia
FROM ciudad
WHERE
    nombre IN (
        'Villa Ensayo',
        'Villa Experimental'
    );
```

![Pregunta 7](./evidencias/pregunta-07.png)

## Pregunta 8

Trasladar «Villa Experimental» al Valle del Cauca sin crear un registro nuevo ni perder datos (comprobación antes y después).

```sql
-- Comprobación antes (Pregunta 8)
SELECT
    c.id_ciudad,
    c.codigo_divipola,
    c.nombre AS ciudad,
    d.codigo_iso3166_2,
    d.nombre AS departamento,
    c.poblacion,
    c.superficie_km2,
    c.activo,
    c.anio_referencia
FROM ciudad c
    INNER JOIN departamento d ON c.id_departamento = d.id_departamento
WHERE
    c.nombre = 'Villa Experimental';

UPDATE ciudad
SET
    id_departamento = (
        SELECT id_departamento
        FROM departamento
        WHERE
            codigo_iso3166_2 = 'CO-VAC'
    )
WHERE
    nombre = 'Villa Experimental'
    AND id_departamento = (
        SELECT id_departamento
        FROM departamento
        WHERE
            codigo_iso3166_2 = 'CO-ZPR'
    );

-- Comprobación después (Pregunta 8)
SELECT
    c.id_ciudad,
    c.codigo_divipola,
    c.nombre AS ciudad,
    d.codigo_iso3166_2,
    d.nombre AS departamento,
    c.poblacion,
    c.superficie_km2,
    c.activo,
    c.anio_referencia
FROM ciudad c
    INNER JOIN departamento d ON c.id_departamento = d.id_departamento
WHERE
    c.nombre = 'Villa Experimental';
```

![Pregunta 8](./evidencias/pregunta-08.png)

## Pregunta 9

Eliminar «Villa Experimental» y verificar que las demás ciudades del Valle del Cauca permanecen intactas (comprobación antes y después).

```sql
-- Comprobación antes (Pregunta 9)
SELECT c.id_ciudad, c.codigo_divipola, c.nombre AS ciudad, c.poblacion, c.superficie_km2, c.activo, c.anio_referencia
FROM ciudad c
    INNER JOIN departamento d ON c.id_departamento = d.id_departamento
WHERE
    d.codigo_iso3166_2 = 'CO-VAC'
ORDER BY c.nombre;

DELETE FROM ciudad
WHERE
    nombre = 'Villa Experimental'
    AND id_departamento = (
        SELECT id_departamento
        FROM departamento
        WHERE
            codigo_iso3166_2 = 'CO-VAC'
    );

-- Comprobación después (Pregunta 9)
SELECT c.id_ciudad, c.codigo_divipola, c.nombre AS ciudad, c.poblacion, c.superficie_km2, c.activo, c.anio_referencia
FROM ciudad c
    INNER JOIN departamento d ON c.id_departamento = d.id_departamento
WHERE
    d.codigo_iso3166_2 = 'CO-VAC'
ORDER BY c.nombre;
```

![Pregunta 9](./evidencias/pregunta-09.png)
