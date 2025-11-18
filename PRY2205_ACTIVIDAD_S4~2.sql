PROMPT ==== CASO 1: LISTADO DE TRABAJADORES ====

SELECT 
    INITCAP(t.appaterno || ' ' || t.apmaterno || ' ' || t.nombre) 
        AS "Nombre Completo Trabajador",

    REGEXP_REPLACE(
        t.numrut || t.dvrut,
        '(\d{1,2})(\d{3})(\d{3})([0-9Kk])',
        '\1.\2.\3-\4'
    ) AS "RUT Trabajador",

    UPPER(tt.desc_categoria) AS "Tipo Trabajador",
    UPPER(c.nombre_ciudad)   AS "Ciudad Trabajador",

    TO_CHAR(t.sueldo_base, '$999G999G999') AS "Sueldo Base"

FROM trabajador t
JOIN tipo_trabajador tt 
       ON t.id_categoria_t = tt.id_categoria
JOIN comuna_ciudad c 
       ON t.id_ciudad = c.id_ciudad

WHERE t.sueldo_base BETWEEN 650000 AND 3000000

ORDER BY 
    c.nombre_ciudad DESC,
    t.sueldo_base ASC;


PROMPT ==== CASO 2: LISTADO CAJEROS ====

SELECT 
    REGEXP_REPLACE(
        t.numrut || t.dvrut,
        '(\d{1,2})(\d{3})(\d{3})([0-9Kk])',
        '\1.\2.\3-\4'
    ) AS "RUT Trabajador",

    INITCAP(t.appaterno || ' ' || t.apmaterno || ' ' || t.nombre) 
        AS "Nombre Trabajador",

    COUNT(tc.nro_ticket)                 AS "Total Tickets",
    TO_CHAR(SUM(tc.monto_ticket), '$999G999G999') AS "Total Vendido",
    TO_CHAR(NVL(SUM(ct.valor_comision), 0), '$999G999G999') AS "Comisión Total",

    UPPER(tt.desc_categoria) AS "Tipo Trabajador",
    UPPER(c.nombre_ciudad)   AS "Ciudad Trabajador"

FROM trabajador t
JOIN tipo_trabajador tt 
       ON t.id_categoria_t = tt.id_categoria
JOIN comuna_ciudad c 
       ON t.id_ciudad = c.id_ciudad

LEFT JOIN tickets_concierto tc 
       ON t.numrut = tc.numrut_t

LEFT JOIN comisiones_ticket ct 
       ON tc.nro_ticket = ct.nro_ticket

WHERE UPPER(tt.desc_categoria) = 'CAJERO'

GROUP BY 
    t.numrut, t.dvrut,
    t.appaterno, t.apmaterno, t.nombre,
    tt.desc_categoria,
    c.nombre_ciudad

HAVING SUM(tc.monto_ticket) > 50000

ORDER BY SUM(tc.monto_ticket) DESC;


PROMPT ==== CASO 3: LISTADO DE BONIFICACIONES ====

SELECT
    REGEXP_REPLACE(
        t.numrut || t.dvrut,
        '(\d{1,2})(\d{3})(\d{3})([0-9Kk])',
        '\1.\2.\3-\4'
    ) AS "RUT Trabajador",

    INITCAP(t.appaterno || ' ' || t.apmaterno || ' ' || t.nombre) 
        AS "Trabajador Nombre",

    EXTRACT(YEAR FROM t.fecing) AS "Año Ingreso",

    (EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM t.fecing)) 
        AS "Años Antigüedad",

    (SELECT COUNT(*) 
     FROM asignacion_familiar af 
     WHERE af.numrut_t = t.numrut) 
        AS "Num. Cargas Familiares",

    UPPER(i.nombre_isapre) AS "Nombre Isapre",

    TO_CHAR(t.sueldo_base, '$999G999G999') AS "Sueldo Base",

    TO_CHAR(
        CASE 
            WHEN UPPER(i.nombre_isapre) = 'FONASA'
                THEN ROUND(t.sueldo_base * 0.01)
            ELSE 0
        END,
        '$999G999G999'
    ) AS "Bono Fonasa",

    TO_CHAR(
        CASE 
            WHEN (EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM t.fecing)) <= 10
                THEN ROUND(t.sueldo_base * 0.10)
            ELSE ROUND(t.sueldo_base * 0.15)
        END,
        '$999G999G999'
    ) AS "Bono Antigüedad",

    UPPER(a.nombre_afp) AS "Nombre AFP",

    UPPER(ecv.desc_estcivil) AS "Estado Civil"

FROM trabajador t
JOIN isapre i 
       ON t.cod_isapre = i.cod_isapre
JOIN afp a 
       ON t.cod_afp = a.cod_afp
JOIN est_civil ec 
       ON ec.numrut_t = t.numrut
JOIN estado_civil ecv
       ON ecv.id_estcivil = ec.id_estcivil_est

WHERE ec.fecter_estcivil IS NULL

ORDER BY t.numrut ASC;


-- FIN DEL SCRIPT.
