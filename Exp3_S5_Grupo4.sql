

PROMPT === CASO1: Consulta solución CASO 1 ===
SELECT  
    c.numrun || '-' || UPPER(c.dvrun)                                           AS rut_cliente,
    INITCAP(
        c.pnombre || ' ' ||
        NVL(c.snombre, '') || ' ' ||
        c.appaterno || ' ' ||
        NVL(c.apmaterno, '')
    )                                                                           AS nombre_completo,
    INITCAP(po.nombre_prof_ofic)                                                AS profesion,
    TO_CHAR(c.fecha_inscripcion, 'DD-MM-YYYY')                                  AS fecha_inscripcion,
    tc.nombre_tipo_cliente                                                      AS tipo_cliente
FROM cliente c
JOIN profesion_oficio po
      ON c.cod_prof_ofic = po.cod_prof_ofic
JOIN tipo_cliente tc
      ON c.cod_tipo_cliente = tc.cod_tipo_cliente
WHERE 
      UPPER(tc.nombre_tipo_cliente) = 'TRABAJADORES DEPENDIENTES'
  AND UPPER(po.nombre_prof_ofic) IN ('CONTADOR', 'VENDEDOR')
  AND EXTRACT(YEAR FROM c.fecha_inscripcion) >
      (
         SELECT ROUND(AVG(EXTRACT(YEAR FROM fecha_inscripcion)))
         FROM cliente
      )
ORDER BY c.numrun ASC;

 PROMPT ===  CASO 2: AUMENTO DE CRÉDITO ===

BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE clientes_cupos_compra';
EXCEPTION
   WHEN OTHERS THEN
      IF SQLCODE != -942 THEN -- ORA-00942: table or view does not exist
         RAISE;
      END IF;
END;
/

-- Creación de la tabla CLIENTES_CUPOS_COMPRA a partir de la consulta
CREATE TABLE clientes_cupos_compra AS
SELECT
    c.numrun || '-' || UPPER(c.dvrun)                                  AS RUT_CLIENTE,
    FLOOR(MONTHS_BETWEEN(SYSDATE, c.fecha_nacimiento) / 12)            AS EDAD,
    TO_CHAR(tc.cupo_disp_compra, '$999G999G999')                       AS CUPO_DISPONIBLE_COMPRA,
    UPPER(tcli.nombre_tipo_cliente)                                    AS TIPO_CLIENTE
FROM cliente c
JOIN tarjeta_cliente tc
      ON tc.numrun = c.numrun
JOIN tipo_cliente tcli
      ON tcli.cod_tipo_cliente = c.cod_tipo_cliente
WHERE tc.cupo_disp_compra >= (
         SELECT MAX(cupo_disp_compra)
         FROM tarjeta_cliente
         WHERE EXTRACT(YEAR FROM fecha_solic_tarjeta) =
               EXTRACT(YEAR FROM SYSDATE) - 1
      )
ORDER BY EDAD ASC;
/

-- Consulta de verificación
SELECT *
FROM clientes_cupos_compra
ORDER BY EDAD ASC, RUT_CLIENTE ASC;
/