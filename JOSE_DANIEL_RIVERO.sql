DROP DATABASE IF EXISTS UNY;
CREATE DATABASE UNY;
USE UNY;

-- 1. ESTRUCTURA DE TABLAS
CREATE TABLE ALUMNO (
    ID INT(5) NOT NULL AUTO_INCREMENT,
    Nombre VARCHAR(30) NOT NULL,
    Apellido VARCHAR(35) NOT NULL,
    Dirección VARCHAR(75) NOT NULL,
    Email VARCHAR(45) DEFAULT NULL,
    Fecha_Nacimiento DATE,
    Estado VARCHAR(70) NOT NULL,
    Municipio VARCHAR(15) DEFAULT NULL,
    PRIMARY KEY (ID)
);

CREATE TABLE HISTORICO_ALUMNO (
    IDALUM INT(5) NOT NULL,
    Nombre VARCHAR(30) NOT NULL,
    Apellido VARCHAR(35) NOT NULL,
    Estado VARCHAR(70) NOT NULL,
    Usuario_Activo VARCHAR(40),
    Fecha_Ingreso DATE,
    Hora_Registro TIME,
    PRIMARY KEY (IDALUM)
);

CREATE TABLE HISTORICO_OPERACIONES (
    ID_BORRADO INT(5) NOT NULL,
    Nombre_BORRADO VARCHAR(30) NOT NULL,
    Apellido_BORRADO VARCHAR(35) NOT NULL,
    Usuario_Activo VARCHAR(40),
    Fecha_Borrado DATE,
    Hora_Borrado TIME,
    PRIMARY KEY (ID_BORRADO)
);

-- 2. DISPARADORES (AUDITORÍA)
DELIMITER //

CREATE TRIGGER trg_auditar_insert
AFTER INSERT ON ALUMNO
FOR EACH ROW
BEGIN
    INSERT INTO HISTORICO_ALUMNO VALUES (NEW.ID, NEW.Nombre, NEW.Apellido, NEW.Estado, USER(), CURDATE(), CURTIME());
END //

CREATE TRIGGER trg_auditar_delete
BEFORE DELETE ON ALUMNO
FOR EACH ROW
BEGIN
    INSERT INTO HISTORICO_OPERACIONES VALUES (OLD.ID, OLD.Nombre, OLD.Apellido, USER(), CURDATE(), CURTIME());
END //

DELIMITER ;

-- 3. PROCEDIMIENTOS ALMACENADOS
DELIMITER //

CREATE PROCEDURE ingresarAlumno(
    IN p_nombre VARCHAR(30), IN p_apellido VARCHAR(35), IN p_dir VARCHAR(75),
    IN p_email VARCHAR(45), IN p_fnac DATE, IN p_est VARCHAR(70), IN p_mun VARCHAR(15)
)
BEGIN
    INSERT INTO ALUMNO (Nombre, Apellido, Dirección, Email, Fecha_Nacimiento, Estado, Municipio)
    VALUES (p_nombre, p_apellido, p_dir, p_email, p_fnac, p_est, p_mun);
END //

CREATE PROCEDURE BuscarAlumno(IN p_id INT)
BEGIN
    SET @v_nombre = (SELECT Nombre FROM ALUMNO WHERE ID = p_id);
    SET @v_apellido = (SELECT Apellido FROM ALUMNO WHERE ID = p_id);
    SELECT @v_nombre AS Nombre_Encontrado, @v_apellido AS Apellido_Encontrado;
END //

DELIMITER ;

-- 4. VISTA
CREATE VIEW Vista_Reporte_Estudiantes AS
SELECT ID, Nombre, Apellido, Email, Estado FROM ALUMNO;

-- 5. PRUEBAS DE EJECUCIÓN (Ejecuta esto en tu video)
CALL ingresarAlumno('Ana', 'Gomez', 'Av. Lara', 'ana@uny.edu', '2001-05-10', 'Lara', 'Iribarren');
CALL ingresarAlumno('Luis', 'Torres', 'Calle 2', 'luis@uny.edu', '2002-06-15', 'Lara', 'Palavecino');
DELETE FROM ALUMNO WHERE ID = 1;

SELECT * FROM ALUMNO;
SELECT * FROM HISTORICO_ALUMNO;
SELECT * FROM HISTORICO_OPERACIONES;
CALL BuscarAlumno(2);

/* 
==========================================================
URL VIDEO DE SUSTENTACIÓN:
https://youtu.be/UYAL9XfGBCQ
==========================================================
*/