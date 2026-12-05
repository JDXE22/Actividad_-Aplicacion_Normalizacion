# Normalización de Base de Datos: Universidad (`universidad_db`)

Proyecto de diseño y normalización de una base de datos relacional en **MySQL**, partiendo de una tabla monolítica sin normalizar (`Universidad`) hasta alcanzar la **Cuarta Forma Normal (4FN)**.

---

## 1. Problema Inicial

El punto de partida es una única tabla que concentra toda la información académica y administrativa en un mismo lugar:

```sql
CREATE TABLE Universidad (
    EstudianteID INT,
    NombreEstudiante VARCHAR(100),
    CursoID INT,
    NombreCurso VARCHAR(100),
    ProfesorID INT,
    NombreProfesor VARCHAR(100),
    Departamento VARCHAR(100)
);
```

### Problemas detectados en el diseño original

- **Redundancia de datos:** Los nombres de estudiantes, cursos, profesores y departamentos se duplican en cada fila cada vez que un estudiante se inscribe en un curso.
- **Anomalías de inserción:** No es posible registrar un nuevo departamento, profesor o curso si todavía no existe un estudiante inscrito en él.
- **Anomalías de actualización:** Si un profesor cambia de departamento o se corrige el nombre de un curso, es necesario actualizar múltiples registros, aumentando el riesgo de inconsistencias.
- **Anomalías de eliminación:** Si se elimina la única inscripción asociada a un curso, se pierde por completo la información del curso, del profesor que lo imparte y de su departamento.

---

## 2. Proceso de Normalización Aplicado

Para resolver los problemas anteriores, se aplicaron de forma progresiva las cuatro primeras formas normales:

### Primera Forma Normal (1FN)

- **Objetivo:** Garantizar que todos los atributos contengan valores atómicos (indivisibles), eliminar grupos repetitivos y establecer llaves primarias (`PRIMARY KEY`) que identifiquen de manera única cada fila.
- **Acciones tomadas:**
  - Se verificó que cada columna almacenara un único valor por celda.
  - Se definieron llaves primarias únicas e incrementales (`AUTO_INCREMENT`) para cada entidad identificada (`EstudianteID`, `CursoID`, `ProfesorID`, `DepartamentoID`) y una clave compuesta para las inscripciones.

### Segunda Forma Normal (2FN)

- **Objetivo:** Cumplir con 1FN y eliminar las **dependencias funcionales parciales** (atributos no clave que dependen solo de una parte de una clave primaria compuesta).
- **Acciones tomadas:**
  - En la tabla original, la clave candidata natural que identifica una matrícula es compuesta: `(EstudianteID, CursoID)`.
  - Sin embargo, `NombreEstudiante` depende únicamente de `EstudianteID`, mientras que `NombreCurso` (junto con los datos del docente) depende únicamente de `CursoID`.
  - Se separaron las entidades independientes en las tablas **`Estudiantes`** y **`Cursos`**, y se creó la tabla asociativa **`Inscripciones(EstudianteID, CursoID)`** para resolver la relación muchos a muchos (`M:N`).

### Tercera Forma Normal (3FN)

- **Objetivo:** Cumplir con 2FN y eliminar las **dependencias transitivas** (atributos no clave que dependen de otro atributo no clave).
- **Acciones tomadas:**
  - Dentro de los datos de cada curso existía una cadena de dependencia transitiva: `CursoID → ProfesorID → NombreProfesor, Departamento`.
  - Se extrajo la tabla **`Profesores`** (`ProfesorID`, `NombreProfesor`) y se vinculó a `Cursos` mediante la llave foránea `ProfesorID`.
  - A su vez, como el departamento es un atributo propio del profesor y no del curso, se creó el catálogo **`Departamentos`** (`DepartamentoID`, `NombreDepto`) y se enlazó a `Profesores` mediante la llave foránea `DepartamentoID`.

### Cuarta Forma Normal (4FN)

- **Objetivo:** Cumplir con 3FN / Forma Normal de Boyce-Codd (FNBC) y eliminar las **dependencias multivaluadas no triviales** (evitar que una misma tabla mezcle dos o más relaciones `1:N` independientes entre sí).
- **Acciones tomadas:**
  - Se validó que cada tabla modele un único hecho o relación independiente:
    - **`Inscripciones`** almacena exclusivamente la relación entre `Estudiantes` y `Cursos`, sin mezclar otros atributos multivaluados independientes (como teléfonos, correos o actividades extracurriculares).
    - **`Cursos`** depende únicamente de un profesor asignado (`ProfesorID`) y **`Profesores`** depende únicamente de un departamento (`DepartamentoID`), evitando combinaciones cartesianas innecesarias entre registros.

---

## 3. Modelo Entidad-Relación (UML E-R)

El diagrama completo se encuentra en la carpeta `diagramas/`. A continuación se muestra la representación lógica del esquema normalizado:

```mermaid
erDiagram
    DEPARTAMENTOS ||--o{ PROFESORES : "pertenece a"
    PROFESORES ||--o{ CURSOS : "imparte"
    ESTUDIANTES ||--o{ INSCRIPCIONES : "realiza"
    CURSOS ||--o{ INSCRIPCIONES : "tiene"

    DEPARTAMENTOS {
        INT DepartamentoID PK
        VARCHAR NombreDepto
    }

    PROFESORES {
        INT ProfesorID PK
        VARCHAR NombreProfesor
        INT DepartamentoID FK
    }

    CURSOS {
        INT CursoID PK
        VARCHAR NombreCurso
        INT ProfesorID FK
    }

    ESTUDIANTES {
        INT EstudianteID PK
        VARCHAR NombreEstudiante
    }

    INSCRIPCIONES {
        INT EstudianteID PK, FK
        INT CursoID PK, FK
    }
```

---

## 4. Estructura de Carpetas

```text
universidad-db-normalizacion/
├── diagramas/
│   └── diagrama_er_universidad.png    # Diagrama UML Entidad-Relación exportado
├── sql/
│   ├── 01_crear_bd.sql                # Script DDL para la creación de universidad_db
│   └── 02_crear_tablas.sql            # Script DDL con las 5 tablas normalizadas y restricciones FK
└── README.md                          # Documentación del proceso de normalización
```

- **`diagramas/`**: Contiene el diagrama UML Entidad-Relación generado a partir del modelo normalizado (ingeniería directa/inversa).
- **`sql/`**: Contiene los scripts DDL separados y ordenados secuencialmente para crear la base de datos y sus tablas respetando la integridad referencial.
- **`README.md`**: Documentación técnica del problema inicial, análisis paso a paso de 1FN a 4FN y guía de uso del repositorio.

---

## 5. Instrucciones de Ejecución

1. Clonar este repositorio:
   ```bash
   git clone https://github.com/JDXE22/Actividad_-Aplicacion_Normalizacion.git
   ```
2. Abrir **MySQL Workbench** (o tu cliente MySQL preferido) y conectarse a una instancia local o remota.
3. Ejecutar el archivo `./normalizacion_db_universidad.sql` para inicializar el esquema `universidad_db` y para crear las tablas (`Estudiantes`, `Departamentos`, `Profesores`, `Cursos` e `Inscripciones`) junto con sus llaves primarias y foráneas.
