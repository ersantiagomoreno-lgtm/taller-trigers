CREATE DATABASE taller;

USE taller;

CREATE TABLE clientes(

	id INT PRIMARY KEY AUTO_INCREMENT,
	nombre VARCHAR(100),
	limite_credito DECIMAL(10,2),
	deuda_actual DECIMAL(10,2)
    
);

CREATE TABLE prestamos(

    id INT PRIMARY KEY AUTO_INCREMENT,
    cliente_id INT,
    monto DECIMAL(10,2),
    fecha DATE
    
);

CREATE TABLE historial_credito(

	id INT PRIMARY KEY AUTO_INCREMENT,
	cliente_id INT,
    deuda_anterior DECIMAL (10,2),
    deuda_nueva DECIMAL (10,2),
    monto_prestamo DECIMAL (10,2),
    fecha DATE
);

-- before insert

DELIMITER //

CREATE TRIGGER vlr_limite_credito
BEFORE INSERT ON prestamos
FOR EACH ROW
BEGIN
	 DECLARE deuda DECIMAL(10,2);
     DECLARE limite DECIMAL(10,2);
     
     SELECT deuda_actual, limite_credito
     INTO deuda, limite 
     FROM clientes
     WHERE id = NEW.cliente_id;
     
     IF deuda+NEW.monto>limite THEN
		 SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'el cliente supera el limite de credito';
    END IF;
    
END //



DELIMITER ;

DELIMITER //

CREATE TRIGGER update_deuda_dps_prestamo
AFTER INSERT ON prestamos
FOR EACH ROW
BEGIN
    DECLARE deuda_anterior DECIMAL(10,2);
    DECLARE deuda_nueva DECIMAL(10,2);
    
    SELECT deuda_actual
    INTO deuda_anterior
	FROM clientes
    WHERE id = NEW.cliente_id;
    
    SET deuda_nueva = deuda_anterior + NEW.monto ;
    
    UPDATE clientes
    SET deuda_actual = deuda_nueva
	WHERE id = NEW.cliente_id;
    
INSERT INTO historial_credito (cliente_id, deuda_anterior, deuda_nueva, monto_prestamo, fecha)
VALUES (NEW.cliente_id, deuda_anterior, deuda_nueva, NEW.monto, NEW.fecha);

    END //

DELIMITER ;
    
DELIMITER //

CREATE TRIGGER antualiza_deuda_dps_update
AFTER UPDATE ON prestamos
FOR EACH ROW
BEGIN
    DECLARE deuda_anterior DECIMAL(10,2);
    DECLARE deuda_nueva DECIMAL(10,2);
    DECLARE diferencia DECIMAL(10,2);

   
    SET diferencia = NEW.monto - OLD.monto;

  
    SELECT deuda_actual
    INTO deuda_anterior
    FROM clientes
    WHERE id = NEW.cliente_id;


    SET deuda_nueva = deuda_anterior + diferencia;


    UPDATE clientes
    SET deuda_actual = deuda_nueva
    WHERE id = NEW.cliente_id;


    INSERT INTO historial_credito(cliente_id, deuda_anterior, deuda_nueva, monto_prestamo, fecha)
    VALUES(NEW.cliente_id, deuda_anterior ,deuda_nueva, diferencia, NEW.fecha);

END //

DELIMITER ;

INSERT INTO clientes (nombre, limite_credito, deuda_actual)
VALUES ('Erick', 1000000, 0);

INSERT INTO prestamos (cliente_id, monto, fecha)
VALUES (1, 400000, '2026-02-19');

INSERT INTO prestamos (cliente_id, monto, fecha)
VALUES (1, 700000, '2026-02-19');

UPDATE prestamos
SET monto = 600000
WHERE id = 1;

SELECT * FROM clientes;
SELECT * FROM prestamos;
SELECT * FROM historial_credito;

