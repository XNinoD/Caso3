-- Script de inicialización de la base de datos (Ejemplo)
CREATE TABLE IF NOT EXISTS exam_table (
    id SERIAL PRIMARY KEY,
    description VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO exam_table (description)
VALUES ('Registro de prueba 1'),
    ('Registro de prueba 2'),
    ('Registro de prueba 3');