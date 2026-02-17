/* =====================================================
   BORRADO DE TABLAS (orden inverso por FK)
===================================================== */

DROP TABLE PAGO             CASCADE CONSTRAINTS;
DROP TABLE DOSIS            CASCADE CONSTRAINTS;
DROP TABLE RECETA           CASCADE CONSTRAINTS;
DROP TABLE MEDICO           CASCADE CONSTRAINTS;
DROP TABLE PACIENTE         CASCADE CONSTRAINTS;
DROP TABLE DIGITADOR        CASCADE CONSTRAINTS;
DROP TABLE DIAGNOSTICO      CASCADE CONSTRAINTS;
DROP TABLE MEDICAMENTO      CASCADE CONSTRAINTS;
DROP TABLE BANCO            CASCADE CONSTRAINTS;
DROP TABLE ESPECIALIDAD     CASCADE CONSTRAINTS;
DROP TABLE COMUNA           CASCADE CONSTRAINTS;


/* =====================================================
   TABLAS BASE SIN DEPENDENCIAS
===================================================== */

CREATE TABLE ESPECIALIDAD(
    id_especialidad     NUMBER GENERATED ALWAYS AS IDENTITY,
    nombre              VARCHAR2(50) NOT NULL
);


ALTER TABLE ESPECIALIDAD
ADD CONSTRAINT especialidad_pk 
PRIMARY KEY (id_especialidad);



CREATE TABLE COMUNA(
    id_comuna           NUMBER GENERATED ALWAYS AS IDENTITY (START WITH 1101 INCREMENT BY 1),
    nombre              VARCHAR2(50) NOT NULL
);


ALTER TABLE COMUNA
ADD CONSTRAINT comuna_pk 
PRIMARY KEY (id_comuna);



CREATE TABLE BANCO(
    cod_banco           NUMBER(2) NOT NULL,
    nombre              VARCHAR2(25) NOT NULL
);

ALTER TABLE BANCO
ADD CONSTRAINT banco_pk PRIMARY KEY (cod_banco);



CREATE TABLE DIAGNOSTICO(
    cod_diagnostico     NUMBER(3) NOT NULL,
    nombre              VARCHAR2(25) NOT NULL
);

ALTER TABLE DIAGNOSTICO
ADD CONSTRAINT diagnostico_pk 
PRIMARY KEY (cod_diagnostico);



CREATE TABLE DIGITADOR(
    rut_digitador       NUMBER(8) NOT NULL,
    dv_digitador        CHAR(1) NOT NULL,
    primer_nombre       VARCHAR2(25),
    primer_apellido     VARCHAR2(25)
);

ALTER TABLE DIGITADOR
ADD CONSTRAINT digitador_pk 
PRIMARY KEY (rut_digitador);

ALTER TABLE DIGITADOR
ADD CONSTRAINT digitador_dv_ck 
CHECK (dv_digitador IN ('0','1','2','3','4','5','6','7','8','9','K'));
-- DV solo permite 0-9 y K



/* =====================================================
   PACIENTE
===================================================== */

CREATE TABLE PACIENTE(
    rut_paciente            VARCHAR2(25) NOT NULL,
    dv_paciente             CHAR(1) NOT NULL,
    primer_nombre           VARCHAR2(25),
    primer_apellido         VARCHAR2(25),
    fecha_nacimiento        DATE, -- Caso 2 reemplaza edad
    telefono                NUMBER(11),
    calle                   VARCHAR2(25),
    numeracion              NUMBER(5),
    id_comuna               NUMBER
);

ALTER TABLE PACIENTE
ADD CONSTRAINT paciente_pk 
PRIMARY KEY (rut_paciente);

ALTER TABLE PACIENTE
ADD CONSTRAINT paciente_dv_ck 
CHECK (dv_paciente IN ('0','1','2','3','4','5','6','7','8','9','K'));

ALTER TABLE PACIENTE
ADD CONSTRAINT paciente_comuna_fk
FOREIGN KEY (id_comuna)
REFERENCES COMUNA(id_comuna);



/* =====================================================
   MEDICO
===================================================== */

CREATE TABLE MEDICO(
    rut_medico                  NUMBER(8) NOT NULL,
    dv_medico                   CHAR(1) NOT NULL,
    primer_nombre               VARCHAR2(25),
    primer_apellido             VARCHAR2(25),
    telefono                    NUMBER(11) UNIQUE, -- Teléfono único
    id_especialidad             NUMBER
);

ALTER TABLE MEDICO
ADD CONSTRAINT medico_pk 
PRIMARY KEY (rut_medico);

ALTER TABLE MEDICO
ADD CONSTRAINT medico_dv_ck
CHECK (dv_medico IN ('0','1','2','3','4','5','6','7','8','9','K'));

ALTER TABLE MEDICO
ADD CONSTRAINT medico_especialidad_fk
FOREIGN KEY (id_especialidad)
REFERENCES ESPECIALIDAD(id_especialidad);



/* =====================================================
   MEDICAMENTO
===================================================== */

CREATE TABLE MEDICAMENTO(
    cod_medicamento             NUMBER(7) GENERATED ALWAYS AS IDENTITY,
    nombre                      VARCHAR2(50) NOT NULL,
    tipo_medicamento            VARCHAR2(20) NOT NULL,
    via_administrativa          VARCHAR2(30) NOT NULL,
    stock                       NUMBER(5) NOT NULL,
    dosis_recomendada           VARCHAR2(50) NOT NULL
);

ALTER TABLE MEDICAMENTO
ADD CONSTRAINT medicamento_pk 
PRIMARY KEY (cod_medicamento);



/* =====================================================
   RECETA
===================================================== */

CREATE TABLE RECETA(
    cod_receta                  NUMBER(7) NOT NULL,
    fecha_emision               DATE NOT NULL,
    fecha_vencimiento           DATE,
    observaciones               VARCHAR2(500),
    id_digitador                NUMBER(8),
    rut_paciente                VARCHAR2(25),
    rut_medico                  NUMBER(8),
    cod_diagnostico             NUMBER(3),      
    tipo_receta                 VARCHAR2(20)
);

ALTER TABLE RECETA
ADD CONSTRAINT receta_pk 
PRIMARY KEY (cod_receta);

ALTER TABLE RECETA
ADD CONSTRAINT receta_digitador_fk
FOREIGN KEY (id_digitador)
REFERENCES DIGITADOR(rut_digitador);

ALTER TABLE RECETA
ADD CONSTRAINT receta_paciente_fk
FOREIGN KEY (rut_paciente)
REFERENCES PACIENTE(rut_paciente);

ALTER TABLE RECETA
ADD CONSTRAINT receta_medico_fk
FOREIGN KEY (rut_medico)
REFERENCES MEDICO(rut_medico);

ALTER TABLE RECETA
ADD CONSTRAINT receta_diagnostico_fk
FOREIGN KEY (cod_diagnostico)
REFERENCES DIAGNOSTICO(cod_diagnostico);



/* =====================================================
   DOSIS (tabla intermedia N:M)
===================================================== */

CREATE TABLE DOSIS(
    cod_medicamento             NUMBER(7),
    cod_receta                  NUMBER(7),
    descripcion_dosis           VARCHAR2(100)
);

ALTER TABLE DOSIS
ADD CONSTRAINT dosis_pk 
PRIMARY KEY (cod_medicamento, cod_receta);


ALTER TABLE DOSIS
ADD CONSTRAINT dosis_medicamento_fk
FOREIGN KEY (cod_medicamento)
REFERENCES MEDICAMENTO(cod_medicamento);

ALTER TABLE DOSIS
ADD CONSTRAINT dosis_receta_fk
FOREIGN KEY (cod_receta)
REFERENCES RECETA(cod_receta);



/* =====================================================
   PAGO
===================================================== */

CREATE TABLE PAGO(
    cod_boleta                  NUMBER(6) NOT NULL,
    cod_receta                  NUMBER(7),
    fecha_pago                  DATE NOT NULL,
    monto_total                 NUMBER(10) NOT NULL,
    metodo_pago                 VARCHAR2(20),
    cod_banco                   NUMBER(2)
);

ALTER TABLE PAGO
ADD CONSTRAINT pago_pk 
PRIMARY KEY (cod_boleta);

ALTER TABLE PAGO
ADD CONSTRAINT pago_receta_fk
FOREIGN KEY (cod_receta)
REFERENCES RECETA(cod_receta);

ALTER TABLE PAGO
ADD CONSTRAINT pago_banco_fk
FOREIGN KEY (cod_banco)
REFERENCES BANCO(cod_banco);

ALTER TABLE PAGO
ADD CONSTRAINT metodo_pago_ck
CHECK (metodo_pago IN ('EFECTIVO','TARJETA','TRANSFERENCIA'));

