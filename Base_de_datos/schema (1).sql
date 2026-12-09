-- -----------------------------------------------------
-- CREACIÓN DE LA BASE DE DATOS 'TEMPLANZA'
-- -----------------------------------------------------
CREATE DATABASE IF NOT EXISTS templanza_db
CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE templanza_db;

-- -----------------------------------------------------
-- 1. SISTEMA DE USUARIOS Y ROLES (RBAC)
-- -----------------------------------------------------
CREATE TABLE usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre_completo VARCHAR(100) NOT NULL,
    dni VARCHAR(15) UNIQUE,
    email VARCHAR(150) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    telefono VARCHAR(20),
    direccion_defecto TEXT,
    rol ENUM('ADMIN', 'CLIENTE', 'LOGISTICA', 'SOPORTE', 'CONTABILIDAD') DEFAULT 'CLIENTE',
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    activo BOOLEAN DEFAULT TRUE
);
CREATE INDEX idx_usuario_email ON usuarios(email);

-- -----------------------------------------------------
-- 2. CATÁLOGO: CATEGORÍAS / COLECCIONES
-- -----------------------------------------------------
CREATE TABLE categorias (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) UNIQUE NOT NULL,
    descripcion TEXT
);

-- -----------------------------------------------------
-- 3. CATÁLOGO: PRODUCTOS GLOBALES
-- -----------------------------------------------------
CREATE TABLE productos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    categoria_id INT,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    precio DECIMAL(10, 2) NOT NULL CHECK (precio >= 0),
    coste_unitario DECIMAL(10, 2) DEFAULT 0.00 CHECK (coste_unitario >= 0),
    imagen_url VARCHAR(255),
    activo BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (categoria_id) REFERENCES categorias(id) ON DELETE SET NULL
);
CREATE INDEX idx_producto_categoria ON productos(categoria_id);

-- -----------------------------------------------------
-- 4. INVENTARIO AVANZADO: VARIANTES DE TALLA, COLOR Y STOCK
-- -----------------------------------------------------
CREATE TABLE variantes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    producto_id INT NOT NULL,
    talla VARCHAR(20) NOT NULL,
    color VARCHAR(30) NOT NULL,
    stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
    codigo_referencia VARCHAR(50) UNIQUE,
    FOREIGN KEY (producto_id) REFERENCES productos(id) ON DELETE CASCADE,
    UNIQUE(producto_id, talla, color)
);

-- -----------------------------------------------------
-- 5. FLUJO DE VENTAS: PEDIDOS (CHECKOUT Y FACTURACIÓN)
-- -----------------------------------------------------
CREATE TABLE pedidos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    codigo_pedido VARCHAR(20) UNIQUE NOT NULL,
    usuario_id INT NOT NULL,
    direccion_envio TEXT NOT NULL,
    metodo_pago ENUM('TARJETA', 'PAYPAL') NOT NULL DEFAULT 'TARJETA',
    estado ENUM('PENDIENTE', 'PROCESANDO', 'ENVIADO', 'ENTREGADO', 'CANCELADO') DEFAULT 'PENDIENTE',
    total DECIMAL(10, 2) NOT NULL CHECK (total >= 0),
    numero_factura VARCHAR(30) UNIQUE,
    fecha_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE RESTRICT
);
CREATE INDEX idx_pedido_estado ON pedidos(estado);
CREATE INDEX idx_pedido_codigo ON pedidos(codigo_pedido);

-- -----------------------------------------------------
-- 6. FLUJO DE VENTAS: LÍNEAS DE PEDIDO
-- -----------------------------------------------------
CREATE TABLE lineas_pedido (
    id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT NOT NULL,
    variante_id INT NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    precio_unitario DECIMAL(10, 2) NOT NULL CHECK (precio_unitario >= 0),
    FOREIGN KEY (pedido_id) REFERENCES pedidos(id) ON DELETE CASCADE,
    FOREIGN KEY (variante_id) REFERENCES variantes(id) ON DELETE RESTRICT
);

-- -----------------------------------------------------
-- 7. GESTIÓN DE INCIDENCIAS (SOPORTE Y DEVOLUCIONES)
-- -----------------------------------------------------
CREATE TABLE incidencias (
    id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT NOT NULL,
    tipo ENUM('DEVOLUCION', 'CAMBIO_TALLA', 'RETRASO', 'OTRO') NOT NULL,
    estado ENUM('ABIERTA', 'EN_REVISION', 'RESUELTA', 'CERRADA') DEFAULT 'ABIERTA',
    descripcion TEXT NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (pedido_id) REFERENCES pedidos(id) ON DELETE CASCADE
);
