-- ============================================================================
-- Actividad 3 · El territorio en datos
-- Base de datos: geografia (MySQL 8.0+ | UTF-8 / utf8mb4)
-- Grupo 05
-- Integrantes del equipo:
--   - Vidal Sinisterra Antony Yesid
--   - Valencia Portocarrero Dylan Enrique
--   - Ruiz Hinestroza Paola Andrea
--   - Celorio Garces David Ferney
-- ============================================================================

USE geografia;

-- ============================================================================
-- FASE 1: CONSULTAS SOBRE LA CARGA ORIGINAL (Preguntas 1 a 4 · Grupo 05)
-- Nota: Ejecutar inmediatamente después de importar data_geografia.sql.
--       Las preguntas 1 y 2 corresponden al check-in en clase; luego ejecutar
--       las preguntas 3 y 4 sobre la carga original antes de C2.
-- ============================================================================

-- Pregunta 1
-- Identifique las ciudades cuyo nombre comienza por «San» o «Santa».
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

-- Pregunta 2
-- Presente las ciudades registradas de Chocó, Valle del Cauca, Cauca y Nariño,
-- indicando su departamento y país.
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

-- Pregunta 3
-- Presente todas las divisiones administrativas de Perú y Ecuador y el nombre
-- de sus ciudades, cuando existan.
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

-- Pregunta 4
-- Determine la cantidad total de registros de cada una de las cuatro tablas.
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

-- ============================================================================
-- FASE 2: PREPARACIÓN COMÚN (Pasos C1 a C9)
-- ============================================================================

-- Paso común C1
-- Agregue a la tabla de ciudades el atributo de población estimada en habitantes.
-- Debe admitir números enteros mayores o iguales a cero y permitir NULL.
ALTER TABLE ciudad
ADD COLUMN poblacion INT UNSIGNED DEFAULT NULL,
ADD CONSTRAINT chk_ciudad_poblacion CHECK (poblacion >= 0);

-- Comprobación C1
DESCRIBE ciudad;

SHOW CREATE TABLE ciudad;

-- Paso común C2
-- Agregue a la tabla de ciudades el atributo de superficie en km² con dos decimales.
-- Si se conoce, debe ser mayor que cero; si se desconoce, debe quedar NULL.
ALTER TABLE ciudad
ADD COLUMN superficie_km2 DECIMAL(10, 2) DEFAULT NULL,
ADD CONSTRAINT chk_ciudad_superficie CHECK (superficie_km2 > 0);

-- Comprobación C2
DESCRIBE ciudad;

SHOW CREATE TABLE ciudad;

-- Paso común C3
-- Agregue a la tabla de ciudades un atributo para indicar si está activo o inactivo.
-- Los registros existentes y nuevos deben quedar activos por defecto.
ALTER TABLE ciudad ADD COLUMN activo BOOLEAN NOT NULL DEFAULT TRUE;

-- Comprobación C3
DESCRIBE ciudad;

SELECT id_ciudad, nombre, activo FROM ciudad LIMIT 10;

-- Paso común C4
-- Agregue a la tabla de ciudades el atributo de año de referencia de las estimaciones.
-- Permita que quede sin valor (NULL) cuando el año se desconozca.
ALTER TABLE ciudad
ADD COLUMN anio_referencia SMALLINT UNSIGNED DEFAULT NULL;

-- Comprobación C4
DESCRIBE ciudad;

-- Paso común C5
-- Cambie la longitud máxima del atributo de nombre en la tabla de ciudades a 200 caracteres,
-- conservando las restricciones existentes (NOT NULL).
ALTER TABLE ciudad MODIFY COLUMN nombre VARCHAR(200) NOT NULL;

-- Comprobación C5
DESCRIBE ciudad;

SHOW CREATE TABLE ciudad;

-- Paso común C6
-- Agregue a la tabla de departamentos un atributo temporal de observaciones (250 caracteres),
-- compruebe que quedó creado y luego elimínelo sin perder los demás datos.
ALTER TABLE departamento
ADD COLUMN observaciones VARCHAR(250) DEFAULT NULL;

-- Comprobación C6 (antes de eliminar)
DESCRIBE departamento;

ALTER TABLE departamento DROP COLUMN observaciones;

-- Comprobación C6 (después de eliminar)
DESCRIBE departamento;

SELECT COUNT(*) AS total_departamentos FROM departamento;

-- Paso común C7
-- Actualice los registros de las diez ciudades con la población y superficie indicadas
-- y año de referencia 2026. No modifique las demás ciudades.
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

-- Paso común C8
-- Agregue a la tabla de divisiones administrativas «Zona de Pruebas» en Colombia,
-- con código internacional CO-ZPR, sin código local y tipo «Zona experimental».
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

-- Paso común C9
-- Agregue a la tabla de ciudades «Puerto Laboratorio» (12000 hab, 40 km²) y
-- «Villa Ensayo» (8000 hab, 25 km²) asociados a la Zona de Pruebas, sin código DIVIPOLA
-- y con año de referencia 2026.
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

-- ============================================================================
-- FASE 3: CONSULTAS DE ANÁLISIS DESPUÉS DE LA PREPARACIÓN COMÚN (Preguntas 5 y 6)
-- ============================================================================

-- Pregunta 5
-- Identifique el nombre de la ciudad o ciudades con la mayor población conocida
-- de la tabla de ciudades, incluyendo empates.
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

-- Pregunta 6
-- Presente todos los departamentos colombianos con la cantidad total de ciudades,
-- cantidad de ciudades con población conocida y porcentaje de cobertura de ese dato.
-- Para departamentos sin ciudades, indique cobertura no aplicable.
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

-- ============================================================================
-- FASE 4: OPERACIONES DE MANTENIMIENTO (Preguntas 7 a 9 · Grupo 05)
-- ============================================================================

-- Pregunta 7
-- Cambie el nombre de Villa Ensayo por Villa Experimental, conservando el mismo
-- registro y los valores de los demás atributos.

-- Comprobación antes (Pregunta 7) Aquí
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

-- Pregunta 8
-- Traslade Villa Experimental al Valle del Cauca sin crear un nuevo registro ni perder sus datos.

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

-- Pregunta 9
-- Elimine de la tabla de ciudades el registro de Villa Experimental.
-- Verifique que los demás registros de ciudades del Valle del Cauca permanezcan intactos.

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