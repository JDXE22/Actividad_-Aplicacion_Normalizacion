CREATE DATABASE IF NOT EXISTS universidad_db;

USE universidad_db;

CREATE TABLE IF NOT EXISTS Estudiantes (
	EstudianteID INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    NombreEstudiante VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS Departamento (
	DepartamentoID INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    NombreDepto VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS Profesores (
	ProfesorID INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    NombreProfesor VARCHAR(100) NOT NULL,
    DepartamentoID INT NULL,
    CONSTRAINT fk_departamendo_id
    FOREIGN KEY (DepartamentoID)
    REFERENCES Departamento(DepartamentoID)
);

CREATE TABLE IF NOT EXISTS Cursos (
	CursoID INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    NombreCurso VARCHAR(100) NOT NULL,
    ProfesorID INT NULL,
    CONSTRAINT fk_profesor_id
    FOREIGN KEY(ProfesorID)
    REFERENCES Profesores(ProfesorID)
    
);

CREATE TABLE IF NOT EXISTS Inscripciones (
	EstudianteID INT NOT NULL,
	CONSTRAINT fk_estudiante_id
    FOREIGN KEY (EstudianteID)
    REFERENCES Estudiantes(EstudianteID), 
    
    CursoID INT NULL,
    CONSTRAINT fk_curso_id
    FOREIGN KEY (CursoID)
    REFERENCES Cursos(CursoID),
    
    PRIMARY KEY(EstudianteID, CursoID)
);

