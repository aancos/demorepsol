*"* use this source file for the definition and implementation of
*"* local helper classes, interface definitions and type
*"* declarations

"! Estados de asistencia
INTERFACE lif_attendance_status.
  CONSTANTS:
    present   TYPE c LENGTH 1 VALUE 'P',
    absent    TYPE c LENGTH 1 VALUE 'A',
    justified TYPE c LENGTH 1 VALUE 'J'.
ENDINTERFACE.


*--------------------------------------------------------------------*
* Curso
*--------------------------------------------------------------------*
CLASS lhc_course DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Course RESULT result.

    METHODS setDefaults FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Course~setDefaults.

    METHODS validateCourse FOR VALIDATE ON SAVE
      IMPORTING keys FOR Course~validateCourse.
ENDCLASS.

CLASS lhc_course IMPLEMENTATION.

  METHOD get_global_authorizations.
    " Sin restricciones: todos los usuarios con acceso al servicio pueden operar.
    " Aqui se enlazaria un objeto de autorizacion (AUTHORITY-CHECK) si se necesita.
  ENDMETHOD.

  METHOD setDefaults.
    READ ENTITIES OF zi_as_course IN LOCAL MODE
      ENTITY Course
        FIELDS ( MinAttendance )
        WITH CORRESPONDING #( keys )
      RESULT DATA(courses).

    DELETE courses WHERE MinAttendance IS NOT INITIAL.
    CHECK courses IS NOT INITIAL.

    MODIFY ENTITIES OF zi_as_course IN LOCAL MODE
      ENTITY Course
        UPDATE FIELDS ( MinAttendance )
        WITH VALUE #( FOR course IN courses ( %tky          = course-%tky
                                              MinAttendance = 75 ) ).
  ENDMETHOD.

  METHOD validateCourse.
    READ ENTITIES OF zi_as_course IN LOCAL MODE
      ENTITY Course
        FIELDS ( CourseID CourseName Teacher StartDate EndDate MinAttendance )
        WITH CORRESPONDING #( keys )
      RESULT DATA(courses)
      ENTITY Course BY \_Session
        FIELDS ( CourseUUID SessionDate )
        WITH CORRESPONDING #( keys )
      RESULT DATA(sessions).

    DATA out_of_range TYPE abap_bool.

    LOOP AT courses INTO DATA(course).
      " Limpia mensajes anteriores de esta validacion
      APPEND VALUE #( %tky        = course-%tky
                      %state_area = 'VALIDATE_COURSE' ) TO reported-course.

      " Campos obligatorios
      IF course-CourseID IS INITIAL.
        APPEND VALUE #( %tky = course-%tky ) TO failed-course.
        APPEND VALUE #( %tky        = course-%tky
                        %state_area = 'VALIDATE_COURSE'
                        %msg        = new_message( id = '00' number = '398' severity = if_abap_behv_message=>severity-error
                                        v1 = 'El codigo del curso es obligatorio' )
                        %element-CourseID = if_abap_behv=>mk-on ) TO reported-course.
      ENDIF.

      IF course-CourseName IS INITIAL.
        APPEND VALUE #( %tky = course-%tky ) TO failed-course.
        APPEND VALUE #( %tky        = course-%tky
                        %state_area = 'VALIDATE_COURSE'
                        %msg        = new_message( id = '00' number = '398' severity = if_abap_behv_message=>severity-error
                                        v1 = 'El nombre del curso es obligatorio' )
                        %element-CourseName = if_abap_behv=>mk-on ) TO reported-course.
      ENDIF.

      IF course-Teacher IS INITIAL.
        APPEND VALUE #( %tky = course-%tky ) TO failed-course.
        APPEND VALUE #( %tky        = course-%tky
                        %state_area = 'VALIDATE_COURSE'
                        %msg        = new_message( id = '00' number = '398' severity = if_abap_behv_message=>severity-error
                                        v1 = 'El profesor es obligatorio' )
                        %element-Teacher = if_abap_behv=>mk-on ) TO reported-course.
      ENDIF.

      IF course-StartDate IS INITIAL.
        APPEND VALUE #( %tky = course-%tky ) TO failed-course.
        APPEND VALUE #( %tky        = course-%tky
                        %state_area = 'VALIDATE_COURSE'
                        %msg        = new_message( id = '00' number = '398' severity = if_abap_behv_message=>severity-error
                                        v1 = 'La fecha de inicio es obligatoria' )
                        %element-StartDate = if_abap_behv=>mk-on ) TO reported-course.
      ENDIF.

      IF course-EndDate IS INITIAL.
        APPEND VALUE #( %tky = course-%tky ) TO failed-course.
        APPEND VALUE #( %tky        = course-%tky
                        %state_area = 'VALIDATE_COURSE'
                        %msg        = new_message( id = '00' number = '398' severity = if_abap_behv_message=>severity-error
                                        v1 = 'La fecha de fin es obligatoria' )
                        %element-EndDate = if_abap_behv=>mk-on ) TO reported-course.
      ENDIF.

      " Control de fechas
      IF course-StartDate IS NOT INITIAL AND course-EndDate IS NOT INITIAL
         AND course-EndDate < course-StartDate.
        APPEND VALUE #( %tky = course-%tky ) TO failed-course.
        APPEND VALUE #( %tky        = course-%tky
                        %state_area = 'VALIDATE_COURSE'
                        %msg        = new_message( id = '00' number = '398' severity = if_abap_behv_message=>severity-error
                                        v1 = 'La fecha de fin no puede ser' v2 = 'anterior a la de inicio' )
                        %element-EndDate = if_abap_behv=>mk-on ) TO reported-course.
      ENDIF.

      " Las sesiones ya creadas deben seguir dentro del rango de fechas del curso
      CLEAR out_of_range.
      IF course-StartDate IS NOT INITIAL AND course-EndDate IS NOT INITIAL
         AND course-EndDate >= course-StartDate.
        LOOP AT sessions INTO DATA(sess) WHERE CourseUUID = course-CourseUUID
                                           AND %is_draft  = course-%is_draft.
          IF sess-SessionDate IS NOT INITIAL
             AND ( sess-SessionDate < course-StartDate OR sess-SessionDate > course-EndDate ).
            out_of_range = abap_true.
            EXIT.
          ENDIF.
        ENDLOOP.
      ENDIF.
      IF out_of_range = abap_true.
        APPEND VALUE #( %tky = course-%tky ) TO failed-course.
        APPEND VALUE #( %tky        = course-%tky
                        %state_area = 'VALIDATE_COURSE'
                        %msg        = new_message( id = '00' number = '398' severity = if_abap_behv_message=>severity-error
                                        v1 = 'Hay sesiones fuera del rango' v2 = 'de fechas del curso' )
                        %element-StartDate = if_abap_behv=>mk-on
                        %element-EndDate   = if_abap_behv=>mk-on ) TO reported-course.
      ENDIF.

      " Porcentaje minimo de asistencia
      IF course-MinAttendance > 100.
        APPEND VALUE #( %tky = course-%tky ) TO failed-course.
        APPEND VALUE #( %tky        = course-%tky
                        %state_area = 'VALIDATE_COURSE'
                        %msg        = new_message( id = '00' number = '398' severity = if_abap_behv_message=>severity-error
                                        v1 = 'El porcentaje minimo de asistencia' v2 = 'debe estar entre 0 y 100' )
                        %element-MinAttendance = if_abap_behv=>mk-on ) TO reported-course.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.


*--------------------------------------------------------------------*
* Alumno
*--------------------------------------------------------------------*
CLASS lhc_student DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS validateStudent FOR VALIDATE ON SAVE
      IMPORTING keys FOR Student~validateStudent.
ENDCLASS.

CLASS lhc_student IMPLEMENTATION.

  METHOD validateStudent.
    READ ENTITIES OF zi_as_course IN LOCAL MODE
      ENTITY Student
        FIELDS ( StudentID StudentName )
        WITH CORRESPONDING #( keys )
      RESULT DATA(students).

    LOOP AT students INTO DATA(student).
      " Limpia mensajes anteriores de esta validacion
      APPEND VALUE #( %tky        = student-%tky
                      %state_area = 'VALIDATE_STUDENT' ) TO reported-student.

      IF student-StudentID IS INITIAL.
        APPEND VALUE #( %tky = student-%tky ) TO failed-student.
        APPEND VALUE #( %tky        = student-%tky
                        %state_area = 'VALIDATE_STUDENT'
                        %msg        = new_message( id = '00' number = '398' severity = if_abap_behv_message=>severity-error
                                        v1 = 'El numero de alumno es obligatorio' )
                        %element-StudentID = if_abap_behv=>mk-on ) TO reported-student.
      ENDIF.

      IF student-StudentName IS INITIAL.
        APPEND VALUE #( %tky = student-%tky ) TO failed-student.
        APPEND VALUE #( %tky        = student-%tky
                        %state_area = 'VALIDATE_STUDENT'
                        %msg        = new_message( id = '00' number = '398' severity = if_abap_behv_message=>severity-error
                                        v1 = 'El nombre del alumno es obligatorio' )
                        %element-StudentName = if_abap_behv=>mk-on ) TO reported-student.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.


*--------------------------------------------------------------------*
* Sesion
*--------------------------------------------------------------------*
CLASS lhc_session DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    " Las entidades dependientes con acciones necesitan su propio metodo de autorizacion
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Session RESULT result.

    METHODS generateAttendance FOR MODIFY
      IMPORTING keys FOR ACTION Session~generateAttendance RESULT result.

    METHODS validateSession FOR VALIDATE ON SAVE
      IMPORTING keys FOR Session~validateSession.
ENDCLASS.

CLASS lhc_session IMPLEMENTATION.

  METHOD get_global_authorizations.
    " Sin restricciones (igual que en el curso)
  ENDMETHOD.

  METHOD generateAttendance.
    " Crea una fila de asistencia (Presente por defecto) para cada alumno
    " del curso que aun no la tenga en esta sesion.
    READ ENTITIES OF zi_as_course IN LOCAL MODE
      ENTITY Session
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(sessions)
      ENTITY Session BY \_Attendance
        FIELDS ( SessionUUID StudentUUID ) WITH CORRESPONDING #( keys )
        RESULT DATA(existing).

    DATA attendance_create TYPE TABLE FOR CREATE zi_as_course\\Session\_Attendance.

    LOOP AT sessions INTO DATA(session).
      READ ENTITIES OF zi_as_course IN LOCAL MODE
        ENTITY Course BY \_Student
          FIELDS ( StudentID StudentName )
          WITH VALUE #( ( %is_draft = session-%is_draft
                          CourseUUID = session-CourseUUID ) )
        RESULT DATA(students).

      DATA(new_students) = students.
      DELETE new_students WHERE StudentUUID IS INITIAL.
      LOOP AT new_students INTO DATA(student).
        IF line_exists( existing[ SessionUUID = session-SessionUUID
                                  %is_draft   = session-%is_draft
                                  StudentUUID = student-StudentUUID ] ).
          DELETE new_students.
        ENDIF.
      ENDLOOP.

      IF new_students IS NOT INITIAL.
        APPEND VALUE #(
          %tky    = session-%tky
          %target = VALUE #( FOR st IN new_students
                             ( %cid        = |ATT_{ session-SessionUUID }_{ st-StudentUUID }|
                               %is_draft   = session-%is_draft
                               CourseUUID  = session-CourseUUID
                               StudentUUID = st-StudentUUID
                               StudentID   = st-StudentID
                               StudentName = st-StudentName
                               Status      = lif_attendance_status=>present ) ) )
          TO attendance_create.
      ENDIF.

      APPEND VALUE #(
        %tky = session-%tky
        %msg = new_message( id = '00' number = '398' severity = if_abap_behv_message=>severity-success
                 v1 = |{ lines( new_students ) }| v2 = 'alumno(s) anadido(s)' v3 = 'a la lista de asistencia' ) )
        TO reported-session.
    ENDLOOP.

    IF attendance_create IS NOT INITIAL.
      MODIFY ENTITIES OF zi_as_course IN LOCAL MODE
        ENTITY Session
          CREATE BY \_Attendance
          FIELDS ( CourseUUID StudentUUID StudentID StudentName Status )
          WITH attendance_create
        MAPPED DATA(mapped_attendance)
        REPORTED DATA(reported_attendance)
        FAILED DATA(failed_attendance).

      reported-attendance = CORRESPONDING #( reported_attendance-attendance ).
      failed-attendance   = CORRESPONDING #( failed_attendance-attendance ).
    ENDIF.

    READ ENTITIES OF zi_as_course IN LOCAL MODE
      ENTITY Session
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(result_sessions).

    result = VALUE #( FOR s IN result_sessions ( %tky = s-%tky %param = s ) ).
  ENDMETHOD.

  METHOD validateSession.
    READ ENTITIES OF zi_as_course IN LOCAL MODE
      ENTITY Session
        FIELDS ( SessionDate CourseUUID )
        WITH CORRESPONDING #( keys )
      RESULT DATA(sessions).

    LOOP AT sessions INTO DATA(session).
      APPEND VALUE #( %tky        = session-%tky
                      %state_area = 'VALIDATE_SESSION' ) TO reported-session.

      IF session-SessionDate IS INITIAL.
        APPEND VALUE #( %tky = session-%tky ) TO failed-session.
        APPEND VALUE #( %tky        = session-%tky
                        %state_area = 'VALIDATE_SESSION'
                        %msg        = new_message( id = '00' number = '398' severity = if_abap_behv_message=>severity-error
                                        v1 = 'La fecha de la sesion es obligatoria' )
                        %element-SessionDate = if_abap_behv=>mk-on ) TO reported-session.
        CONTINUE.
      ENDIF.

      READ ENTITIES OF zi_as_course IN LOCAL MODE
        ENTITY Course
          FIELDS ( StartDate EndDate )
          WITH VALUE #( ( %is_draft = session-%is_draft
                          CourseUUID = session-CourseUUID ) )
        RESULT DATA(courses).

      CHECK courses IS NOT INITIAL.
      DATA(course) = courses[ 1 ].

      IF ( course-StartDate IS NOT INITIAL AND session-SessionDate < course-StartDate )
         OR ( course-EndDate IS NOT INITIAL AND session-SessionDate > course-EndDate ).
        APPEND VALUE #( %tky = session-%tky ) TO failed-session.
        APPEND VALUE #( %tky        = session-%tky
                        %state_area = 'VALIDATE_SESSION'
                        %msg        = new_message( id = '00' number = '398' severity = if_abap_behv_message=>severity-error
                                        v1 = 'La fecha de la sesion debe estar dentro' v2 = 'de las fechas del curso' )
                        %element-SessionDate = if_abap_behv=>mk-on ) TO reported-session.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.


*--------------------------------------------------------------------*
* Asistencia
*--------------------------------------------------------------------*
CLASS lhc_attendance DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Attendance RESULT result.

    METHODS setPresent FOR MODIFY
      IMPORTING keys FOR ACTION Attendance~setPresent RESULT result.

    METHODS setAbsent FOR MODIFY
      IMPORTING keys FOR ACTION Attendance~setAbsent RESULT result.

    METHODS setJustified FOR MODIFY
      IMPORTING keys FOR ACTION Attendance~setJustified RESULT result.
ENDCLASS.

CLASS lhc_attendance IMPLEMENTATION.

  METHOD get_global_authorizations.
    " Sin restricciones (igual que en el curso)
  ENDMETHOD.

  METHOD setPresent.
    MODIFY ENTITIES OF zi_as_course IN LOCAL MODE
      ENTITY Attendance
        UPDATE FIELDS ( Status )
        WITH VALUE #( FOR key IN keys ( %tky = key-%tky
                                        Status = lif_attendance_status=>present ) ).

    READ ENTITIES OF zi_as_course IN LOCAL MODE
      ENTITY Attendance
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(attendances).

    result = VALUE #( FOR a IN attendances ( %tky = a-%tky %param = a ) ).
  ENDMETHOD.

  METHOD setAbsent.
    MODIFY ENTITIES OF zi_as_course IN LOCAL MODE
      ENTITY Attendance
        UPDATE FIELDS ( Status )
        WITH VALUE #( FOR key IN keys ( %tky = key-%tky
                                        Status = lif_attendance_status=>absent ) ).

    READ ENTITIES OF zi_as_course IN LOCAL MODE
      ENTITY Attendance
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(attendances).

    result = VALUE #( FOR a IN attendances ( %tky = a-%tky %param = a ) ).
  ENDMETHOD.

  METHOD setJustified.
    MODIFY ENTITIES OF zi_as_course IN LOCAL MODE
      ENTITY Attendance
        UPDATE FIELDS ( Status )
        WITH VALUE #( FOR key IN keys ( %tky = key-%tky
                                        Status = lif_attendance_status=>justified ) ).

    READ ENTITIES OF zi_as_course IN LOCAL MODE
      ENTITY Attendance
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(attendances).

    result = VALUE #( FOR a IN attendances ( %tky = a-%tky %param = a ) ).
  ENDMETHOD.

ENDCLASS.
