@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Asistencia'
define view entity ZI_AS_Attendance
  as select from zas_asist
  association to parent ZI_AS_Session as _Session on $projection.SessionUUID = _Session.SessionUUID
  association [1..1] to ZI_AS_Course  as _Course  on $projection.CourseUUID  = _Course.CourseUUID
{
  key attendance_uuid         as AttendanceUUID,
      session_uuid            as SessionUUID,
      course_uuid             as CourseUUID,
      student_uuid            as StudentUUID,
      student_id              as StudentID,
      student_name            as StudentName,
      status                  as Status,

      // P = Presente, A = Ausente, J = Justificado
      cast( case status
              when 'P' then 'Presente'
              when 'A' then 'Ausente'
              when 'J' then 'Justificado'
              else ''
            end as abap.char(12) ) as StatusText,

      cast( case status
              when 'P' then 3
              when 'A' then 1
              when 'J' then 2
              else 0
            end as abap.int1 )     as StatusCriticality,

      remarks                 as Remarks,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at   as LocalLastChangedAt,

      _Session,
      _Course
}
