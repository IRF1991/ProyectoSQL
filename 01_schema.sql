-- Creación de la base de datos ProyectoSQL
CREATE DATABASE IF NOT EXISTS ProyectoSQL;
USE ProyectoSQL;

-- Se creará una tabla Dim_Periodo, la cuál no es estrictamente necesaria tener, pero sí que aporta un modelo relacional al proyecto
-- Lo que sí consigo con esto es evitar insertar un año distinto a los que necesito en el análisis
CREATE TABLE Dim_Periodo (
    periodo YEAR PRIMARY KEY
);

-- Creación de la tabla Nacimientos_Andalucia
CREATE TABLE IF NOT EXISTS Nacimientos_Andalucia (
    id INT AUTO_INCREMENT PRIMARY KEY,		-- id único usado cómo PRIMARY KEY
    comunidad_autonoma VARCHAR(100),		-- Contiene la comunidad autónoma, Andalucía en este caso
    edad_madre VARCHAR(20),					-- Edad de la madre en el momento del parto
    mes_nacimiento VARCHAR(20),				-- Mes en el que nació el bebé
    sexo VARCHAR(20),						-- Sexo del recién nacido
    periodo YEAR,							-- Año de los nacimiento
    total INT,								-- Total de nacimientos para ese rango
    CONSTRAINT fk_nac_and_periodo
		FOREIGN KEY (periodo) REFERENCES Dim_Periodo(periodo)
);

-- Creación de la tabla Nacimientos_Totales
CREATE TABLE IF NOT EXISTS Nacimientos_Totales (
    id INT AUTO_INCREMENT PRIMARY KEY,		-- id único usado cómo PRIMARY KEY
    comunidad_autonoma VARCHAR(100),		-- Contiene la comunidad autónoma, en este caso es la región de España completa
    edad_madre VARCHAR(20),					-- Edad de la madre en el momento del parto
    mes_nacimiento VARCHAR(20),				-- Mes en el que nació el bebé
    sexo VARCHAR(20),						-- Sexo del recién nacido
    periodo YEAR,							-- Año de los nacimiento
    total INT,		 						-- Total de nacimientos para ese rango
    CONSTRAINT fk_nac_tot_periodo
        FOREIGN KEY (periodo) REFERENCES Dim_Periodo(periodo)
);

-- Creación de la tabla Defunciones_Andalucia
CREATE TABLE IF NOT EXISTS Defunciones_Andalucia (
    id INT AUTO_INCREMENT PRIMARY KEY,		-- id único usado cómo PRIMARY KEY
    comunidad_autonoma VARCHAR(100),		-- Contiene la comunidad autónoma, Andalucía en este caso
    sexo VARCHAR(20),						-- Sexo de la persona fallecida
    rango_edad VARCHAR(30),					-- Rango de edad en el que se encuentra la persona fallecida
    periodo YEAR,							-- Año de fallecimiento
    total INT,								-- Total de fallecimientos para ese rango
    CONSTRAINT fk_def_and_periodo
        FOREIGN KEY (periodo) REFERENCES Dim_Periodo(periodo)
);

-- Creación de la tabla Defunciones_Totales
CREATE TABLE IF NOT EXISTS Defunciones_Totales (
    id INT AUTO_INCREMENT PRIMARY KEY,		-- id único usado cómo PRIMARY KEY
    comunidad_autonoma VARCHAR(100),		-- Contiene la comunidad autónoma, en este caso es la región de España completa
    sexo VARCHAR(20),						-- Sexo de la persona fallecida
    rango_edad VARCHAR(30),					-- Rango de edad en el que se encuentra la persona fallecida
    periodo YEAR,							-- Año de fallecimiento
    total INT,								-- Total de fallecimientos para ese rango
    CONSTRAINT fk_def_tot_periodo
        FOREIGN KEY (periodo) REFERENCES Dim_Periodo(periodo)
);

-- Creación de la tabla Matrimonios_Andalucía
CREATE TABLE IF NOT EXISTS Matrimonios_Andalucia (
    id INT AUTO_INCREMENT PRIMARY KEY,		-- id único usado cómo PRIMARY KEY
    comunidad_autonoma VARCHAR(100), 		-- Contiene la comunidad autónoma, Andalucía en este caso
    sexo VARCHAR(20),						-- Sexo de la persona o personas que contrajeron matrimonio
    edad VARCHAR(30),						-- Edad de la persona o personas que contrajeron matrimonio
    periodo YEAR,							-- Año del matrimonio
    total INT NULL,  						-- Total de matrimonios para ese rango // Podría ser NULL en caos de no haber dato numérico
    CONSTRAINT fk_mat_and_periodo
        FOREIGN KEY (periodo) REFERENCES Dim_Periodo(periodo)
);

-- Creación de la tabla Matrimonios_Totales
CREATE TABLE IF NOT EXISTS Matrimonios_Totales (
    id INT AUTO_INCREMENT PRIMARY KEY,		-- id único usado cómo PRIMARY KEY
    comunidad_autonoma VARCHAR(100), 		-- Contiene la comunidad autónoma, en este caso es la región de España completa
    sexo VARCHAR(20),						-- Sexo de la persona o personas que contrajeron matrimonio
    edad VARCHAR(30),						-- Edad de la persona o personas que contrajeron matrimonio
    periodo YEAR,							-- Año del matrimonio
    total INT NULL,  						-- Total de matrimonios para ese rango // Podría ser NULL en caos de no haber dato numérico
    CONSTRAINT fk_mat_tot_periodo
        FOREIGN KEY (periodo) REFERENCES Dim_Periodo(periodo)
);