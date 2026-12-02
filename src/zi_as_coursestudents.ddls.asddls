@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Resumen de alumnos por curso (auxiliar)'
define view entity ZI_AS_CourseStudents
  as select from ZC_AS_StudentReport
{
  key CourseUUID,

      cast( count(*) as abap.int4 ) as StudentsCount,

      cast( sum( case when AttendanceCriticality = 1 then 1 else 0 end ) as abap.int4 ) as StudentsBelowMin,

      avg( AttendancePct as abap.dec(5,1) ) as AvgAttendancePct
}
group by
  CourseUUID
