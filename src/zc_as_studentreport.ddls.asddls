@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Informe de asistencia por alumno'
@Metadata.allowExtensions: true
define view entity ZC_AS_StudentReport
  as select from zas_alumno as Student
    inner join   zas_curso   as Course on Course.course_uuid = Student.course_uuid
    left outer join ZI_AS_AttendStats as Stats on Stats.StudentUUID = Student.student_uuid
  association [1..1] to ZC_AS_CourseReport as _Course on $projection.CourseUUID = _Course.CourseUUID
{
  key Student.student_uuid   as StudentUUID,
      Student.course_uuid    as CourseUUID,
      Course.course_id       as CourseID,
      Course.course_name     as CourseName,
      Course.min_attendance  as MinAttendance,
      Student.student_id     as StudentID,
      Student.student_name   as StudentName,

      coalesce( Stats.Total, 0 )     as SessionsTotal,
      coalesce( Stats.Present, 0 )   as SessionsPresent,
      coalesce( Stats.Absent, 0 )    as SessionsAbsent,
      coalesce( Stats.Justified, 0 ) as SessionsJustified,
      coalesce( Stats.Attended, 0 )  as SessionsAttended,

      cast(
        case when coalesce( Stats.Total, 0 ) = 0
             then cast( 0 as abap.dec(5,1) )
             else cast( division( Stats.Attended * 100, Stats.Total, 1 ) as abap.dec(5,1) )
        end
        as abap.dec(5,1) )       as AttendancePct,

      // 0 = sin datos, 1 = rojo (bajo el minimo), 3 = verde
      cast(
        case when coalesce( Stats.Total, 0 ) = 0
             then 0
             when Stats.Attended * 100 < Course.min_attendance * Stats.Total
             then 1
             else 3
        end
        as abap.int1 )           as AttendanceCriticality,

      _Course
}
