-- Lección 1: Creación de la base de datos
CREATE DATABASE IF NOT EXISTS AlkeWallet;
USE AlkeWallet;
SHOW DATABASES;
SHOW TABLES;
-- Lección 4: Creación de tablas

-- Tabla Usuario
CREATE TABLE Usuario (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    correo_electronico VARCHAR(100) UNIQUE NOT NULL,
    contraseña VARCHAR(255) NOT NULL,
    saldo DECIMAL(15, 2) DEFAULT 0.00
);

-- Tabla Moneda
CREATE TABLE Moneda (
    currency_id INT PRIMARY KEY AUTO_INCREMENT,
    currency_name VARCHAR(50) NOT NULL,
    currency_symbol VARCHAR(10) NOT NULL
);

-- Tabla Transacción
CREATE TABLE Transaccion (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    sender_user_id INT NOT NULL,
    receiver_user_id INT NOT NULL,
    importe DECIMAL(15, 2) NOT NULL,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    currency_id INT NOT NULL,
    FOREIGN KEY (sender_user_id) REFERENCES Usuario(user_id),
    FOREIGN KEY (receiver_user_id) REFERENCES Usuario(user_id),
    FOREIGN KEY (currency_id) REFERENCES Moneda(currency_id)
);
SHOW TABLES;
DESCRIBE Usuario;
DESCRIBE Moneda;
DESCRIBE Transaccion;

-- Lección 2: Consultas

-- Consulta para obtener el nombre de la moneda elegida por un usuario específico (por ejemplo, user_id = 1)
-- Se obtiene la moneda más usada por el usuario en sus transacciones como emisor del dinero.
SELECT m.currency_name
FROM Transaccion t
JOIN Moneda m ON t.currency_id = m.currency_id
WHERE t.sender_user_id = 1
GROUP BY t.currency_id
ORDER BY COUNT(*) DESC
LIMIT 1;
-- Consulta para obtener todas las transacciones registradas.
SELECT * FROM Transaccion;
-- Consulta para obtener todas las transacciones realizadas por un usuario específico (por ejemplo, user_id = 1).
SELECT * FROM Transaccion WHERE sender_user_id = 1;
-- Sentencia DML para modificar el campo correo electrónico de un usuario específico.
UPDATE Usuario SET correo_electronico = 'nuevo_correo@ejemplo.com' WHERE user_id= 1;
-- Sentencia para eliminar los datos de una transacción (eliminado de la fila completa).
DELETE FROM Transaccion WHERE transaction_id = 1;
-- Unir las tablas transaccion y usuario mediante INNER JOIN
SELECT 
    t.transaction_id,
    CONCAT('De: ', s.nombre, ' → Para: ', r.nombre) as participantes,
    CONCAT(t.importe, ' ', m.currency_symbol) as monto,
    DATE_FORMAT(t.transaction_date, '%d/%m/%Y %H:%i') as fecha_formateada
FROM Transaccion t
INNER JOIN Usuario s ON t.sender_user_id = s.user_id
INNER JOIN Usuario r ON t.receiver_user_id = r.user_id
INNER JOIN Moneda m ON t.currency_id = m.currency_id
WHERE t.importe > 100000
ORDER BY t.transaction_date DESC;

-- Practicar sub‐consultas para obtener el total de transacciones por usuario.
SELECT 
    u.user_id,
    u.nombre,
    (SELECT COUNT(*) FROM Transaccion t WHERE t.sender_user_id = u.user_id) as transacciones_enviadas,
    (SELECT COUNT(*) FROM Transaccion t WHERE t.receiver_user_id = u.user_id) as transacciones_recibidas,
    (SELECT COUNT(*) FROM Transaccion t WHERE t.sender_user_id = u.user_id OR t.receiver_user_id = u.user_id) as total_transacciones
FROM Usuario u
ORDER BY total_transacciones DESC;

-- Total enviado y recibido por usuario
SELECT 
    u.user_id,
    u.nombre,
    SUM(CASE WHEN t.sender_user_id = u.user_id THEN t.importe ELSE 0 END) as total_enviado,
    SUM(CASE WHEN t.receiver_user_id = u.user_id THEN t.importe ELSE 0 END) as total_recibido,
    (SUM(CASE WHEN t.receiver_user_id = u.user_id THEN t.importe ELSE 0 END) - 
     SUM(CASE WHEN t.sender_user_id = u.user_id THEN t.importe ELSE 0 END)) as balance_neto
FROM Usuario u
LEFT JOIN Transaccion t ON u.user_id = t.sender_user_id OR u.user_id = t.receiver_user_id
GROUP BY u.user_id, u.nombre
ORDER BY balance_neto DESC;

-- Insertar monedas
INSERT INTO Moneda (currency_name, currency_symbol) VALUES 
('Peso chileno', 'CLP'),
('Dólar estadounidense', 'USD'),
('Euro', 'EUR');

-- Insertar usuarios
INSERT INTO Usuario (nombre, correo_electronico, contraseña, saldo) VALUES
('Juan Pérez', 'juan@example.com', 'password123', 100000.00),
('Ana Gómez', 'ana@example.com', 'securepass', 50000.00);

INSERT INTO Usuario (nombre, correo_electronico, contraseña, saldo) VALUES
('María González', 'maria.gonzalez@email.com', 'hashed_password_2', 2500000.00),
('Carlos López', 'carlos.lopez@email.com', 'hashed_password_3', 750000.00),
('Ana Rodríguez', 'ana.rodriguez@email.com', 'hashed_password_4', 3200000.00),
('Pedro Sánchez', 'pedro.sanchez@email.com', 'hashed_password_5', 500000.00);
DESCRIBE Usuario;
-- Insertar transacciones
INSERT INTO Transaccion (sender_user_id, receiver_user_id, importe, currency_id) VALUES
(1, 2, 15000.00, 1),
(2, 1, 1000.00, 2);
START TRANSACTION;

-- usuario 1 envía 10000 al usuario 2 en moneda 1
UPDATE Usuario SET saldo = saldo - 10000 WHERE user_id = 1;
UPDATE Usuario SET saldo = saldo + 10000 WHERE user_id = 2;

INSERT INTO Transaccion (sender_user_id, receiver_user_id, importe, currency_id) VALUES (1, 2, 10000, 1);

COMMIT;

-- Simulación de error: Transferencia con saldo insuficiente
-- Demostración de ROLLBACK (Atomicidad - ACID)

-- Iniciar transacción
START TRANSACTION;

-- Intentar transferencia con saldo insuficiente
-- Carlos (user_id = 6) solo tiene 750000.00, se intenta debitar 500000000.00
UPDATE usuario
SET saldo = saldo - 500000000.00
WHERE user_id = 6;

-- Verificar que viola la restricción CHECK (saldo >= 0)
-- Error detectado → se debe revertir la transacción
ROLLBACK;

-- Verificar que los datos no cambiaron
SELECT * FROM usuario
WHERE user_id = 6;
