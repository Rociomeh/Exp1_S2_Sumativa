SET SERVEROUTPUT ON;

-- Configuración
VARIABLE b_fecha_proceso VARCHAR2(10);
EXEC :b_fecha_proceso := TO_CHAR(SYSDATE, 'DD/MM/YYYY');
TRUNCATE TABLE USUARIO_CLAVE;

DECLARE
    v_run_emp           empleado.NUMRUN_EMP%TYPE; 
    v_dv_emp            empleado.DVRUN_EMP%TYPE;  
    v_pnombre_emp       empleado.PNOMBRE_EMP%TYPE; 
    v_appaterno_emp     empleado.APPATERNO_EMP%TYPE; 
    v_apmaterno_emp     empleado.APMATERNO_EMP%TYPE;
    v_id_estcivil       empleado.ID_ESTADO_CIVIL%TYPE;
    
    -- Variables internas
    v_nombre_completo   VARCHAR2(100);
    v_nombre_usuario    VARCHAR2(50);
    v_clave_usuario     VARCHAR2(50);
    v_rut_formateado    VARCHAR2(20);
    v_sub_apellido      VARCHAR2(10);
    v_fecha_sufijo      VARCHAR2(6);
    v_contador_exito    NUMBER(3) := 0; 
    
BEGIN
    FOR i IN 100 .. 320 LOOP
        BEGIN
            -- Recuperar datos
            SELECT NUMRUN_EMP, DVRUN_EMP, PNOMBRE_EMP, APPATERNO_EMP, APMATERNO_EMP, ID_ESTADO_CIVIL
            INTO v_run_emp, v_dv_emp, v_pnombre_emp, v_appaterno_emp, v_apmaterno_emp, v_id_estcivil
            FROM EMPLEADO
            WHERE ID_EMP = i;

            -- Cálculos
            v_nombre_usuario := SUBSTR(v_pnombre_emp, 1, 3) || LENGTH(v_pnombre_emp) || SUBSTR(v_run_emp, -2);
            
            v_sub_apellido := LOWER(SUBSTR(v_appaterno_emp, 1, 2));
            v_fecha_sufijo := TO_CHAR(TO_DATE(:b_fecha_proceso, 'DD/MM/YYYY'), 'MMYYYY');

            CASE v_id_estcivil
                WHEN 10 THEN v_clave_usuario := v_sub_apellido || 'SOL' || v_fecha_sufijo;
                WHEN 20 THEN v_clave_usuario := v_sub_apellido || 'CAS' || v_fecha_sufijo;
                WHEN 30 THEN v_clave_usuario := v_sub_apellido || 'DIV' || v_fecha_sufijo;
                WHEN 40 THEN v_clave_usuario := v_sub_apellido || 'VIU' || v_fecha_sufijo;
                ELSE         v_clave_usuario := v_sub_apellido || 'X' || v_fecha_sufijo;
            END CASE;

            -- Armar nombre y rut
            v_nombre_completo := v_pnombre_emp || ' ' || v_appaterno_emp || ' ' || v_apmaterno_emp;
            v_rut_formateado := v_run_emp || '-' || v_dv_emp;
            
            INSERT INTO USUARIO_CLAVE (ID_EMP, RUN_EMPLEADO, NOMBRE_COMPLETO, NOMBRE_USUARIO, CLAVE_USUARIO)
            VALUES (i, v_rut_formateado, v_nombre_completo, v_nombre_usuario, v_clave_usuario);
            
            v_contador_exito := v_contador_exito + 1;

        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;
        END;
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('¡ÉXITO! Total empleados procesados: ' || v_contador_exito);
END;
/

SELECT * FROM USUARIO_CLAVE ORDER BY ID_EMP;