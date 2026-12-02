# Control de asistencia a cursos (RAP, ABAP Cloud)

Aplicación RAP **managed + draft**, OData V4 UI (Fiori Elements).

## Modelo

```
Curso (root)
 ├── Alumno      (% de asistencia calculado, en rojo si baja del mínimo del curso)
 └── Sesión
      └── Asistencia  (Presente / Ausente / Justificado por alumno)
```

- Asistencia cuenta **Presente + Justificado** como asistida. Para cambiarlo: `ZI_AS_AttendStats` (campo `Attended`).
- Mínimo de asistencia por defecto: 75 % (determinación `setDefaults`).
- En la sesión, la acción **Generar lista de asistencia** crea una fila (Presente) por cada alumno que aún no la tenga.
  En la tabla de asistencia, selecciona filas y pulsa **Presente / Ausente / Justificado**.

## Informe de asistencia por curso

Solo lectura, sobre datos **activos** (los borradores sin guardar no cuentan). Se abre desde el mismo service binding, entidad `CourseReport`:

- Lista: curso, sesiones, alumnos, alumnos bajo el mínimo (con semáforo) y % medio de asistencia.
- Detalle del curso: resumen + tabla por alumno (presente / ausente / justificado / % de asistencia, ordenada de menor a mayor %).
- Vistas: `ZC_AS_CourseReport`, `ZC_AS_StudentReport` y las auxiliares `ZI_AS_CourseStudents`, `ZI_AS_CourseSessions`.

## Orden de creación en ADT (paquete p. ej. `ZAS_ASISTENCIA`)

Los ficheros de `src/` llevan la extensión de ADT/abapGit. Crea cada objeto en ADT y pega el contenido, en este orden:

1. Tablas: `zas_curso`, `zas_alumno`, `zas_sesion`, `zas_asist`
2. Tablas draft: `zas_d_curso`, `zas_d_alumno`, `zas_d_sesion`, `zas_d_asist`
3. CDS interface: `zi_as_attendstats`, `zi_as_attendance`, `zi_as_session`, `zi_as_student`, `zi_as_course`
   (activa todo junto con Ctrl+Shift+F3 si hay dependencias circulares)
4. Behavior definition `zi_as_course` → crea la clase `zbp_i_as_course` y pega `.clas.abap` y la pestaña *Local Types* (`.clas.locals_imp.abap`)
5. CDS projection: `zc_as_attendance`, `zc_as_session`, `zc_as_student`, `zc_as_course`
6. Behavior definition de proyección `zc_as_course`
   Informe (activa juntas por la dependencia circular `ZC_AS_CourseReport` ↔ `ZC_AS_StudentReport`):
   `zi_as_coursesessions`, `zi_as_coursestudents`, `zc_as_studentreport`, `zc_as_coursereport`
7. Metadata extensions: `zc_as_*.ddlx` (incluye las del informe)
8. Service definition `zui_as_asistencia`
9. **Service binding** `ZUI_AS_ASISTENCIA_O4` (tipo *OData V4 – UI*): créalo en ADT, actívalo y pulsa *Preview* sobre `Course`.

## Aviso

No se ha podido compilar contra un sistema ABAP, así que **es posible que haya errores menores de sintaxis** al activar.
Tampoco se incluyen los XML de metadatos de abapGit, por eso la importación es manual.
Si prefieres renombrar el prefijo `ZAS_`, haz un buscar/reemplazar global.

Limitaciones conocidas:
- Si borras un alumno, sus filas de asistencia previas se conservan.
- La autorización es global y está abierta (`get_global_authorizations` vacío).
