@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Estadistica de asistencia por alumno'
define view entity ZI_AS_AttendStats
  as select from zas_asist
{
  key student_uuid as StudentUUID,

      // Sesiones registradas para el alumno
      cast( count(*) as abap.int4 ) as Total,

      // Sesiones con asistencia: Presente (P) o Justificado (J)
      cast( sum( case when status = 'P' or status = 'J' then 1 else 0 end ) as abap.int4 ) as Attended,

      cast( sum( case when status = 'P' then 1 else 0 end ) as abap.int4 ) as Present,
      cast( sum( case when status = 'A' then 1 else 0 end ) as abap.int4 ) as Absent,
      cast( sum( case when status = 'J' then 1 else 0 end ) as abap.int4 ) as Justified
}
group by
  student_uuid
