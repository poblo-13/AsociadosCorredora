-- caso 1 Listado de Clientes con Rango de Renta
SELECT
    TO_CHAR(c.numrut_cli, 'FM99G999G999', 'NLS_NUMERIC_CHARACTERS = ''.,''') || '-' || c.dvrut_cli AS "RUT Cliente",
    
    c.nombre_cli || ' ' || c.appaterno_cli || ' ' || c.apmaterno_cli AS "Nombre Completo Cliente",
    
    c.direccion_cli AS "Dirección Cliente",
    
    TO_CHAR(c.renta_cli, 'L999G999G999', 'NLS_CURRENCY=''$'' NLS_NUMERIC_CHARACTERS = ''.,''') AS "Renta Cliente",
    
    c.celular_cli AS "Celular Cliente",
    
    CASE
        WHEN c.renta_cli > 500000 THEN 'TRAMO 1'
        WHEN c.renta_cli BETWEEN 400000 AND 500000 THEN 'TRAMO 2'
        WHEN c.renta_cli BETWEEN 200000 AND 399999 THEN 'TRAMO 3'
        WHEN c.renta_cli < 200000 THEN 'TRAMO 4'
        ELSE 'Sin Tramo'
    END AS "Trama Renta Cliente"
FROM
    CLIENTE c
WHERE
    c.renta_cli BETWEEN &RENTA_MINIMA AND &RENTA_MAXIMA
    
    AND c.celular_cli IS NOT NULL
ORDER BY
    "Nombre Completo Cliente" ASC;
    

-- caso 2 Sueldo Promedio por Categoría de Empleado
SELECT
    e.id_categoria_emp AS "CODIGO_CATEGORIA",

    CASE e.id_categoria_emp
        WHEN 1 THEN 'Gerente'
        WHEN 2 THEN 'Supervisor'
        WHEN 3 THEN 'Ejecutivo de Arriendo'
        WHEN 4 THEN 'Auxiliar'
        ELSE 'Otra Categoría'
    END AS "DESCRIPCION_CATEGORIA",
    
    COUNT(e.numrut_emp) AS "CANTIDAD_EMPLEADOS",

    CASE e.id_sucursal
        WHEN 10 THEN 'Sucursal Las Condes'
        WHEN 20 THEN 'Sucursal Santiago Centro'
        WHEN 30 THEN 'Sucursal Providencia'
        WHEN 40 THEN 'Sucursal Vitacura'
        ELSE 'Otra Sucursal'
    END AS "SUCURSAL",
    
    TO_CHAR(
        ROUND(AVG(e.sueldo_emp)), 
        'L999G999G999', 
        'NLS_CURRENCY=''$'' NLS_NUMERIC_CHARACTERS = ''.,'''
    ) AS "SUELDO PROMEDIO"
FROM
    EMPLEADO e
GROUP BY
    e.id_categoria_emp, e.id_sucursal
HAVING
    AVG(e.sueldo_emp) > &SUELDO_PROMEDIO_MINIMO
ORDER BY
    AVG(e.sueldo_emp) DESC;
    
    
-- caso 3 Arriendo Promedio por Tipo de Propiedad
SELECT
    p.id_tipo_propiedad AS "CODIGO_TIPO",
    
    CASE p.id_tipo_propiedad
        WHEN 'A' THEN 'CASA'
        WHEN 'B' THEN 'DEPARTAMENTO'
        WHEN 'C' THEN 'LOCAL'
        WHEN 'D' THEN 'PARCELA SIN CASA'
        WHEN 'E' THEN 'PARCELA CON CASA'
        ELSE 'Otro Tipo'
    END AS "DESCRIPCION_TIPO",
    
    COUNT(p.nro_propiedad) AS "TOTAL_PROPIEDADES",
    
    TO_CHAR(
        ROUND(AVG(p.valor_arriendo)), 
        'L999G999G999', 
        'NLS_CURRENCY=''$'' NLS_NUMERIC_CHARACTERS = ''.,'''
    ) AS "PROMEDIO_ARRIENDO",
    
    TO_CHAR(
        ROUND(AVG(p.superficie), 2),
        'FM999G999G990D00',
        'NLS_NUMERIC_CHARACTERS = ''.,'''
    ) AS "PROMEDIO_SUPERFICIE",
    
    TO_CHAR(
        ROUND(AVG(p.valor_arriendo / p.superficie)),
        'L9G999G999',
        'NLS_CURRENCY=''$'' NLS_NUMERIC_CHARACTERS = ''.,'''
    ) AS "VALOR_ARRIENDO_M2",
    
    CASE
        WHEN AVG(p.valor_arriendo / p.superficie) > 10000 THEN 'Alto'
        WHEN AVG(p.valor_arriendo / p.superficie) BETWEEN 5000 AND 10000 THEN 'Medio'
        WHEN AVG(p.valor_arriendo / p.superficie) < 5000 THEN 'Económico'
        ELSE 'Sin Clasificación'
    END AS "CLASIFICACION"
FROM
    PROPIEDAD p
GROUP BY
    p.id_tipo_propiedad
HAVING
    AVG(p.valor_arriendo / p.superficie) > 1000
ORDER BY
    AVG(p.valor_arriendo / p.superficie) DESC;