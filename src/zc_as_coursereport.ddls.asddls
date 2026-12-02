@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Informe de asistencia por curso'
@Metadata.allowExtensions: true
define view entity ZC_AS_CourseReport
  as select from zas_curso as Course
    left outer join ZI_AS_CourseStudents as Students on Students.CourseUUID = Course.course_uuid
    left outer join ZI_AS_CourseSessions as Sessions on Sessions.CourseUUID = Course.course_uuid
  association [0..*] to ZC_AS_StudentReport as _Students on _Students.CourseUUID = $projection.CourseUUID
{
  key Course.course_uuid     as CourseUUID,
      Course.course_id       as CourseID,
      Course.course_name     as CourseName,
      Course.teacher         as Teacher,
      Course.start_date      as StartDate,
      Course.end_date        as EndDate,
      Course.min_attendance  as MinAttendance,

      coalesce( Sessions.SessionsCount, 0 )     as SessionsCount,
      coalesce( Students.StudentsCount, 0 )     as StudentsCount,
      coalesce( Students.StudentsBelowMin, 0 )  as StudentsBelowMin,
      cast( coalesce( Students.AvgAttendancePct, cast( 0 as abap.dec(5,1) ) ) as abap.dec(5,1) ) as AvgAttendancePct,

      // 1 = hay alumnos bajo el minimo, 3 = todos correctos, 0 = sin alumnos
      cast(
        case when coalesce( Students.StudentsCount, 0 ) = 0 then 0
             when coalesce( Students.StudentsBelowMin, 0 ) > 0 then 1
             else 3
        end
        as abap.int1 )                          as CourseCriticality,

      _Students
}
