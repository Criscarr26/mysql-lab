-- All example rows in this file are synthetic educational data.
/* Exercise 1 */
/* Table Students */
create database estudiantes;
use estudiantes;
create table Estudiante (
    EstudianteID int primary key,
    Nombre varchar(50),
    Apellido varchar(50),
    Email varchar(100)
);

/* Table Courses */
create table Curso (
    CursoID int primary key,
    NombreCurso varchar(100),
    Créditos int
);

/* Table Enrollments */
create table Inscripción (
    InscripciónID int primary key,
    FechaInscripción date,
    NotaFinal decimal(4,2),
    EstudianteID int,
    CursoID int,
    foreign key (EstudianteID) references Estudiante(EstudianteID),
    foreign key (CursoID) references Curso(CursoID)
);

/* Exercise 2 */
/* Table Patients */
create database pacientes;
use pacientes;
create table Paciente (
    PacienteID int primary key,
    Nombre varchar(50),
    Apellido varchar(50),
    FechaNacimiento date
);

/* Table Doctors */
create table Medico (
    MedicoID int primary key,
    Nombre varchar(50),
    Especialidad varchar(100)
);

/* Table Appointments */
create table Cita (
    CitaID int primary key,
    FechaCita date,
    HoraCita time,
    Diagnostico text,
    PacienteID int,
    MedicoID int,
    foreign key (PacienteID) references Paciente(PacienteID),
    foreign key (MedicoID) references Medico(MedicoID)
);

