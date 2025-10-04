------------------------------------------------------------
-- SEMANA 8
-- Exequiel Venegas
------------------------------------------------------------

ALTER SESSION SET "_Oracle_Script"=TRUE;

DROP USER PRY2204_S8 CASCADE;

CREATE USER PRY2204_S8 
IDENTIFIED BY "PRY2204.semana_8" 
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP
QUOTA UNLIMITED ON USERS;

GRANT CREATE SESSION TO PRY2204_S8;

GRANT RESOURCE TO PRY2204_S8;

ALTER USER PRY2204_S8 DEFAULT ROLE RESOURCE;

------------------------------------------------------------
-- 1. LIMPIEZA DE TABLAS (DROPS EN ORDEN INVERSO)
------------------------------------------------------------

DROP TABLE DETALLE_VENTA CASCADE CONSTRAINTS;
DROP TABLE PRODUCTO CASCADE CONSTRAINTS;
DROP TABLE VENTA CASCADE CONSTRAINTS;
DROP TABLE MEDIO_PAGO CASCADE CONSTRAINTS;
DROP TABLE VENDEDOR CASCADE CONSTRAINTS;
DROP TABLE ADMINISTRATIVO CASCADE CONSTRAINTS;
DROP TABLE EMPLEADO CASCADE CONSTRAINTS;
DROP TABLE SALUD CASCADE CONSTRAINTS;
DROP TABLE AFP CASCADE CONSTRAINTS;
DROP TABLE MARCA CASCADE CONSTRAINTS;
DROP TABLE CATEGORIA CASCADE CONSTRAINTS;
DROP TABLE PROVEEDOR CASCADE CONSTRAINTS;
DROP TABLE COMUNA CASCADE CONSTRAINTS;
DROP TABLE REGION CASCADE CONSTRAINTS;
------------------------------------------------------------
-- 2. CREACIÓN DE TABLAS BASE
------------------------------------------------------------

CREATE TABLE REGION (
    id_region NUMBER PRIMARY KEY,
    nom_region VARCHAR2(50) NOT NULL
);

CREATE TABLE COMUNA (
    id_comuna NUMBER PRIMARY KEY,
    nom_comuna VARCHAR2(50) NOT NULL,
    id_region NUMBER NOT NULL,
    CONSTRAINT fk_comuna_region FOREIGN KEY (id_region) REFERENCES REGION(id_region)
);

CREATE TABLE PROVEEDOR (
    id_proveedor NUMBER PRIMARY KEY,
    nom_proveedor VARCHAR2(50) NOT NULL,
    direccion VARCHAR2(100),
    telefono VARCHAR2(20),
    correo VARCHAR2(100),
    id_comuna NUMBER NOT NULL,
    CONSTRAINT fk_proveedor_comuna FOREIGN KEY (id_comuna) REFERENCES COMUNA(id_comuna)
);

CREATE TABLE CATEGORIA (
    id_categoria NUMBER PRIMARY KEY,
    nom_categoria VARCHAR2(50) NOT NULL
);

CREATE TABLE MARCA (
    id_marca NUMBER PRIMARY KEY,
    nom_marca VARCHAR2(50) NOT NULL
);

CREATE TABLE AFP (
    id_afp NUMBER GENERATED ALWAYS AS IDENTITY (START WITH 210 INCREMENT BY 6),
    nom_afp VARCHAR2(50) NOT NULL,
    CONSTRAINT pk_afp PRIMARY KEY (id_afp)
);

CREATE TABLE SALUD (
    id_salud NUMBER PRIMARY KEY,
    nom_salud VARCHAR2(50) NOT NULL
);

CREATE TABLE EMPLEADO (
    id_empleado NUMBER PRIMARY KEY,
    rut_empleado VARCHAR2(20) NOT NULL UNIQUE,
    nombre VARCHAR2(25) NOT NULL,
    apellido_paterno VARCHAR2(25) NOT NULL,
    apellido_materno VARCHAR2(25),
    fecha_contratacion DATE NOT NULL,
    sueldo_base NUMBER NOT NULL,
    bono_jefatura NUMBER,
    tipo_empleado VARCHAR2(20) NOT NULL,
    activo CHAR(1) DEFAULT 'S',
    id_salud NUMBER NOT NULL,
    id_afp NUMBER NOT NULL,
    CONSTRAINT fk_empleado_salud FOREIGN KEY (id_salud) REFERENCES SALUD(id_salud),
    CONSTRAINT fk_empleado_afp FOREIGN KEY (id_afp) REFERENCES AFP(id_afp)
);

CREATE TABLE ADMINISTRATIVO (
    id_empleado NUMBER PRIMARY KEY,
    CONSTRAINT fk_admin_empleado FOREIGN KEY (id_empleado) REFERENCES EMPLEADO(id_empleado)
);

CREATE TABLE VENDEDOR (
    id_empleado NUMBER PRIMARY KEY,
    comision NUMBER,
    CONSTRAINT fk_vendedor_empleado FOREIGN KEY (id_empleado) REFERENCES EMPLEADO(id_empleado)
);

CREATE TABLE MEDIO_PAGO (
    id_mpago NUMBER PRIMARY KEY,
    nombre_mpago VARCHAR2(50) NOT NULL
);

CREATE TABLE VENTA (
    id_venta NUMBER GENERATED ALWAYS AS IDENTITY (START WITH 5050 INCREMENT BY 3),
    fecha_venta DATE NOT NULL,
    total_venta NUMBER NOT NULL,
    id_mpago NUMBER NOT NULL,
    id_empleado NUMBER NOT NULL,
    CONSTRAINT pk_venta PRIMARY KEY (id_venta),
    CONSTRAINT fk_venta_medio FOREIGN KEY (id_mpago) REFERENCES MEDIO_PAGO(id_mpago),
    CONSTRAINT fk_venta_empleado FOREIGN KEY (id_empleado) REFERENCES EMPLEADO(id_empleado)
);

CREATE TABLE PRODUCTO (
    id_producto NUMBER PRIMARY KEY,
    nom_producto VARCHAR2(50) NOT NULL,
    precio NUMBER(10,2) NOT NULL,
    stock NUMBER NOT NULL,
    id_categoria NUMBER NOT NULL,
    id_marca NUMBER NOT NULL,
    id_proveedor NUMBER NOT NULL,
    CONSTRAINT fk_producto_categoria FOREIGN KEY (id_categoria) REFERENCES CATEGORIA(id_categoria),
    CONSTRAINT fk_producto_marca FOREIGN KEY (id_marca) REFERENCES MARCA(id_marca),
    CONSTRAINT fk_producto_proveedor FOREIGN KEY (id_proveedor) REFERENCES PROVEEDOR(id_proveedor)
);

CREATE TABLE DETALLE_VENTA (
    id_detalle NUMBER PRIMARY KEY,
    id_venta NUMBER NOT NULL,
    id_producto NUMBER NOT NULL,
    cantidad NUMBER NOT NULL,
    subtotal NUMBER NOT NULL,
    CONSTRAINT fk_detalle_venta FOREIGN KEY (id_venta) REFERENCES VENTA(id_venta),
    CONSTRAINT fk_detalle_producto FOREIGN KEY (id_producto) REFERENCES PRODUCTO(id_producto)
);

------------------------------------------------------------
-- 3. REGLAS DE NEGOCIO (ALTER TABLE)
------------------------------------------------------------

ALTER TABLE EMPLEADO ADD CONSTRAINT ck_sueldo_min CHECK (sueldo_base >= 400000);
ALTER TABLE VENDEDOR ADD CONSTRAINT ck_comision CHECK (comision BETWEEN 0 AND 0.25);
ALTER TABLE PRODUCTO ADD CONSTRAINT ck_stock_min CHECK (stock >= 3);
ALTER TABLE PROVEEDOR ADD CONSTRAINT unq_prov_correo UNIQUE (correo);
ALTER TABLE MARCA ADD CONSTRAINT unq_marca_nombre UNIQUE (nom_marca);
ALTER TABLE DETALLE_VENTA ADD CONSTRAINT ck_detalle_cantidad CHECK (cantidad > 0);

------------------------------------------------------------
-- 4. INSERCIÓN DE DATOS (DML)
------------------------------------------------------------

-- REGIÓN
INSERT INTO REGION VALUES (1,'Región Metropolitana');
INSERT INTO REGION VALUES (2,'Valparaíso');
INSERT INTO REGION VALUES (3,'Biobío');
INSERT INTO REGION VALUES (4,'Los Lagos');

-- AFP (valores según el modelo de incremento)
INSERT INTO AFP (nom_afp) VALUES ('AFP Habitat');
INSERT INTO AFP (nom_afp) VALUES ('AFP Cuprum');
INSERT INTO AFP (nom_afp) VALUES ('AFP Provida');
INSERT INTO AFP (nom_afp) VALUES ('AFP PlanVital');

-- SALUD
INSERT INTO SALUD VALUES (2050,'Fonasa');
INSERT INTO SALUD VALUES (2060,'Isapre Colmena');
INSERT INTO SALUD VALUES (2070,'Isapre Banmédica');
INSERT INTO SALUD VALUES (2080,'Isapre Cruz Blanca');

-- MEDIOS DE PAGO
INSERT INTO MEDIO_PAGO VALUES (11,'Efectivo');
INSERT INTO MEDIO_PAGO VALUES (12,'Tarjeta Débito');
INSERT INTO MEDIO_PAGO VALUES (13,'Tarjeta Crédito');
INSERT INTO MEDIO_PAGO VALUES (14,'Cheque');

-- EMPLEADOS
INSERT INTO EMPLEADO VALUES (750,'750111111-1','Marcela','González','Pérez',DATE '2022-03-15',950000,80000,'Administrativo','S',2050,210);
INSERT INTO EMPLEADO VALUES (753,'753222222-2','José','Muñoz','Ramírez',DATE '2021-07-10',900000,75000,'Vendedor','S',2060,216);
INSERT INTO EMPLEADO VALUES (756,'756333333-3','Verónica','Soto','Alarcón',DATE '2020-01-05',880000,70000,'Vendedor','S',2070,222);
INSERT INTO EMPLEADO VALUES (759,'759444444-4','Luis','Reyes','Fuentes',DATE '2023-04-01',560000,NULL,'Vendedor','S',2070,228);
INSERT INTO EMPLEADO VALUES (762,'762555555-5','Claudia','Fernández','Lagos',DATE '2023-04-15',600000,NULL,'Vendedor','S',2070,210);
INSERT INTO EMPLEADO VALUES (765,'765666666-6','Carlos','Navarro','Vega',DATE '2023-01-01',610000,NULL,'Administrativo','S',2060,216);
INSERT INTO EMPLEADO VALUES (768,'768777777-7','Javiera','Pino','Rojas',DATE '2023-05-15',650000,NULL,'Administrativo','S',2050,210);
INSERT INTO EMPLEADO VALUES (771,'771888888-8','Diego','Mella','Contreras',DATE '2023-05-12',620000,NULL,'Vendedor','S',2060,216);
INSERT INTO EMPLEADO VALUES (774,'774999999-9','Fernanda','Salas','Herrera',DATE '2023-05-18',570000,NULL,'Vendedor','S',2070,228);
INSERT INTO EMPLEADO VALUES (777,'777101010-0','Tomás','Vidal','Espinoza',DATE '2023-06-01',530000,NULL,'Vendedor','S',2050,222);

-- VENTAS
INSERT INTO VENTA (fecha_venta,total_venta,id_mpago,id_empleado) VALUES (DATE '2023-05-15',225990,12,771);
INSERT INTO VENTA (fecha_venta,total_venta,id_mpago,id_empleado) VALUES (DATE '2023-10-23',524990,13,777);
INSERT INTO VENTA (fecha_venta,total_venta,id_mpago,id_empleado) VALUES (DATE '2023-02-17',466990,11,759);

------------------------------------------------------------
-- 5. CONSULTAS DE INFORME (FIGURAS 3 Y 4)
------------------------------------------------------------

-- INFORME 1: Sueldo total estimado con bonificación
SELECT 
    e.id_empleado AS IDENTIFICADOR,
    e.nombre || ' ' || e.apellido_paterno || ' ' || e.apellido_materno AS "NOMBRE COMPLETO",
    e.sueldo_base AS SALARIO,
    e.bono_jefatura AS BONIFICACION,
    (e.sueldo_base + e.bono_jefatura) AS "SALARIO SIMULADO"
FROM EMPLEADO e
WHERE e.activo = 'S' AND e.bono_jefatura IS NOT NULL
ORDER BY (e.sueldo_base + e.bono_jefatura) DESC, e.apellido_paterno DESC;

-- INFORME 2: Sueldo base entre 550.000 y 800.000 con aumento del 8%
SELECT 
    e.nombre || ' ' || e.apellido_paterno || ' ' || e.apellido_materno AS EMPLEADO,
    e.sueldo_base AS SUELDO,
    (e.sueldo_base * 0.08) AS "POSIBLE AUMENTO",
    (e.sueldo_base * 1.08) AS "SALARIO SIMULADO"
FROM EMPLEADO e
WHERE e.sueldo_base BETWEEN 550000 AND 800000
ORDER BY e.sueldo_base ASC;

-- FIN DEL SCRIPT
