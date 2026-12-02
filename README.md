# Control de asistencia a cursos (RAP, ABAP Cloud)

Aplicación RAP **managed + draft**, OData V4 UI (Fiori Elements).
Funciona en **BTP ABAP Environment** y en **S/4HANA on-premise 2022 o superior** (ver [Despliegue en S/4HANA on-premise](#despliegue-en-s4hana-on-premise)).

## Modelo

### Modelo de datos

```mermaid
erDiagram
    ZAS_CURSO  ||--o{ ZAS_ALUMNO : "tiene"
    ZAS_CURSO  ||--o{ ZAS_SESION : "tiene"
    ZAS_SESION ||--o{ ZAS_ASIST  : "contiene"
    ZAS_ALUMNO ||--o{ ZAS_ASIST  : "registra"

    ZAS_CURSO {
        uuid course_uuid PK
        char10 course_id
        char80 course_name
        char255 description
        char80 teacher
        dats start_date
        dats end_date
        int1 min_attendance
    }
    ZAS_ALUMNO {
        uuid student_uuid PK
        uuid course_uuid FK
        char10 student_id
        char80 student_name
        char120 email
    }
    ZAS_SESION {
        uuid session_uuid PK
        uuid course_uuid FK
        dats session_date
        char120 topic
    }
    ZAS_ASIST {
        uuid attendance_uuid PK
        uuid session_uuid FK
        uuid course_uuid FK
        uuid student_uuid FK
        char10 student_id
        char80 student_name
        char1 status "P, A o J"
        char120 remarks
    }
```

Cada tabla tiene su tabla draft (`zas_d_*`) con los mismos campos más `%admin`.

### Árbol del Business Object (RAP)

```mermaid
flowchart TD
    C["<b>Course</b> (root)<br/>ZI_AS_Course / ZC_AS_Course<br/>determination setDefaults<br/>validation validateCourse"]
    S["<b>Student</b><br/>ZI_AS_Student<br/>% asistencia calculado"]
    SE["<b>Session</b><br/>ZI_AS_Session<br/>action generateAttendance<br/>validation validateSession"]
    A["<b>Attendance</b><br/>ZI_AS_Attendance<br/>actions setPresent / setAbsent / setJustified"]

    C -- "composition _Student" --> S
    C -- "composition _Session" --> SE
    SE -- "composition _Attendance<br/>(internal create)" --> A

    ST["ZI_AS_AttendStats<br/>(agregado por alumno)"]
    ST -. "left outer join" .-> S

    subgraph Informe["Informe (solo lectura)"]
        CR["ZC_AS_CourseReport"]
        SR["ZC_AS_StudentReport"]
        CR -- "_Students" --> SR
    end
    ST -.-> SR
```

### Funcionamiento

- Asistencia cuenta **Presente + Justificado** como asistida. Para cambiarlo: `ZI_AS_AttendStats` (campo `Attended`).
- Mínimo de asistencia por defecto: 75 % (determinación `setDefaults`).
- En la sesión, la acción **Generar lista de asistencia** crea una fila (Presente) por cada alumno que aún no la tenga.
  En la tabla de asistencia, selecciona filas y pulsa **Presente / Ausente / Justificado**.

## Informe de asistencia por curso

Solo lectura, sobre datos **activos** (los borradores sin guardar no cuentan). Se abre desde el mismo service binding, entidad `CourseReport`:

- Lista: curso, sesiones, alumnos, alumnos bajo el mínimo (con semáforo) y % medio de asistencia.
- Detalle del curso: resumen + tabla por alumno (presente / ausente / justificado / % de asistencia, ordenada de menor a mayor %).
- Vistas: `ZC_AS_CourseReport`, `ZC_AS_StudentReport` y las auxiliares `ZI_AS_CourseStudents`, `ZI_AS_CourseSessions`.

## Importación con abapGit (recomendada)

`src/` contiene el código fuente y los XML de metadatos de abapGit (`.tabl.xml`, `.ddls.xml`, `.ddlx.xml`, `.bdef.xml`, `.srvd.xml`, `.clas.xml`, `package.devc.xml`). Los XML se han generado a partir de ejemplos reales de abapGit, pero **no se han probado contra un sistema**.

1. Crea el paquete `ZAS_ASISTENCIA` (con transporte si es on-premise).
2. En abapGit: *New Online* → URL de este repositorio → paquete `ZAS_ASISTENCIA` → *Pull*.
3. Activa todos los objetos inactivos (en ADT: *Ctrl+Shift+F3*, o desde abapGit). Hay dependencias circulares entre vistas, así que actívalas juntas.
4. **Crea el service binding a mano** `ZUI_AS_ASISTENCIA_O4` (tipo *OData V4 – UI*, service definition `ZUI_AS_ASISTENCIA`), actívalo y pulsa *Publish*: no se incluye su XML porque depende del sistema.

Notas:
- Los lenguajes de ABAP de los objetos no están fijados en los XML: heredan el del paquete.
- Las tablas están en XML clásico (DD02V/DD03P), no como código fuente. Las versiones en código fuente (`.astablds`) están en [adt-tables/](adt-tables/) por si prefieres crearlas a mano en ADT.
- Si abapGit protesta por algún XML, usa el método manual de abajo.

## Orden de creación manual en ADT (paquete p. ej. `ZAS_ASISTENCIA`)

Alternativa sin abapGit: crea cada objeto en ADT y pega el contenido de `src/` (las tablas están en `adt-tables/`), en este orden:

1. Tablas: `zas_curso`, `zas_alumno`, `zas_sesion`, `zas_asist`
2. Tablas draft: `zas_d_curso`, `zas_d_alumno`, `zas_d_sesion`, `zas_d_asist`
3. CDS interface: `zi_as_attendstats`, `zi_as_attendance`, `zi_as_session`, `zi_as_student`, `zi_as_course`
   (activa todo junto con Ctrl+Shift+F3 si hay dependencias circulares)
4. Behavior definition `zi_as_course` → crea la clase `zbp_i_as_course` y pega `.clas.abap` y la pestaña *Local Types* (`.clas.locals_imp.abap`)
5. CDS projection: `zc_as_attendance`, `zc_as_session`, `zc_as_student`, `zc_as_course`
6. Behavior definition de proyección `zc_as_course`
7. Informe (actívalas juntas: hay dependencia circular entre `ZC_AS_CourseReport` y `ZC_AS_StudentReport`):
   `zi_as_coursesessions`, `zi_as_coursestudents`, `zc_as_studentreport`, `zc_as_coursereport`
8. Metadata extensions: `zc_as_*.ddlx` (incluye las del informe)
9. Service definition `zui_as_asistencia`
10. **Service binding** `ZUI_AS_ASISTENCIA_O4` (tipo *OData V4 – UI*): créalo en ADT, actívalo y pulsa *Preview* sobre `Course`.

## Despliegue en S/4HANA on-premise

### Requisitos

| Tema | Recomendación |
|---|---|
| Release | **S/4HANA 2022 o superior** (ABAP 7.57+). Con 2021 o anterior, probablemente haya que adaptar sintaxis (ver más abajo). |
| Herramientas | ADT (Eclipse) reciente, con proyecto ABAP al sistema. |
| Paquete | Un paquete Z propio, con **lenguaje ABAP "ABAP for Cloud Development"** si tu release lo ofrece (2022+). El código solo usa APIs permitidas en ABAP Cloud, así que también compila con *Standard ABAP*. |
| Transporte | Asigna una orden de transporte al crear el primer objeto (en BTP trial no hacía falta). |
| Frontend | SAP Fiori Launchpad + SAP Gateway embebido (componente SAP_GWFND), con servicios OData V4 activos. |

### Diferencias respecto a BTP

1. **Service binding:** además de activarlo, pulsa **Publish** (*Local Service Endpoint*). Esto lo registra en `/IWFND/V4_ADMIN` del hub embebido. Si falla, revisa en esa transacción que el grupo de servicio esté publicado y que el servicio ICF `/sap/opu/odata4` esté activo (SICF).
2. **Preview en navegador:** usa la URL del botón *Preview* del binding. Si el sistema no tiene Fiori Elements preview activo, comprueba `/UI2/FLP` y el servicio `/sap/bc/ui5_ui5/ui2/ushell`.
3. **Tile en Fiori Launchpad (opcional):**
   - Crea un objeto semántico `ZASISTENCIA` (transacción `/UI2/SEMOBJ`).
   - En Manage Launchpad App Descriptor Items (`/UI2/FLPD_CUST` o app *Manage Launchpad Spaces/Pages*), crea una app **SAP Fiori elements V4** que apunte al service binding `ZUI_AS_ASISTENCIA_O4`, entidad `Course` (la gestión) y otra para `CourseReport` (el informe).
   - Asigna el catálogo/rol correspondiente a los usuarios.
4. **Autorizaciones de ejecución:** el usuario debe tener acceso al servicio OData V4: el *service group* publicado se autoriza con el objeto `S_SERVICE` (tipo `HT`/`IWSG` según release). Si no usas Launchpad, basta con el rol técnico del servicio.
5. **Cliente:** las tablas son dependientes de cliente (`client` / `mandt`); los datos son por mandante. No hay cambios en el código.
6. **Control de acceso CDS:** las vistas usan `@AccessControl.authorizationCheck: #NOT_REQUIRED` y el BDEF `authorization master ( global )` sin comprobación. Para producción conviene:
   - Crear un objeto de autorización `ZAS_CURSO` (campo `ACTVT`, y opcionalmente `ZAS_CURSO_ID`) en SU21.
   - Implementar `get_global_authorizations` con `AUTHORITY-CHECK OBJECT 'ZAS_CURSO' ID 'ACTVT' FIELD '02'`.
   - Añadir un DCL (`DEFINE ROLE`) sobre `ZI_AS_Course` y cambiar a `#CHECK`.

### Posibles adaptaciones según release

| Si tu release… | Qué cambiar |
|---|---|
| Quieres mensajes propios | Los mensajes usan la clase estándar `00` nº `398` (`& & & &`) para funcionar en cualquier release on-premise. Si prefieres textos traducibles, crea una clase de mensajes `ZAS_MSG` y cambia `id` y `number` en las llamadas a `new_message( ... )`. En BTP la clase `00` puede no estar disponible: allí usa `new_message_with_text( ... )`. |
| No admite tablas definidas como código fuente (`.astablds`) | Crear las tablas en SE11 con los mismos campos y tipos de datos. La estructura draft es `sych_bdl_draft_admin_inc` incluida como `%admin`. |
| No admite `strict ( 2 )` | Usar `strict;` y revisar los avisos del BDEF. |

### Pasos

1. Crea el paquete `ZAS_ASISTENCIA` y la orden de transporte.
2. Sigue el [orden de creación en ADT](#orden-de-creación-en-adt-paquete-p-ej-zas_asistencia).
3. Activa y publica el service binding (*Publish*).
4. Prueba con *Preview* sobre `Course` y `CourseReport`.
5. Libera la orden de transporte y llévala a QA/PRD con el procedimiento habitual.
6. (Opcional) Crea el tile en Fiori Launchpad y asigna roles.

## Aviso

No se ha podido compilar contra un sistema ABAP, así que **es posible que haya errores menores de sintaxis** al activar.
Si prefieres renombrar el prefijo `ZAS_`, haz un buscar/reemplazar global.

Limitaciones conocidas:
- Si borras un alumno, sus filas de asistencia previas se conservan.
- La autorización es global y está abierta (`get_global_authorizations` vacío); ver el punto 6 de [Diferencias respecto a BTP](#diferencias-respecto-a-btp).
