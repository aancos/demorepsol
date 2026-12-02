@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sesion'
define view entity ZI_AS_Session
  as select from zas_sesion
  association to parent ZI_AS_Course as _Course on $projection.CourseUUID = _Course.CourseUUID
  composition [0..*] of ZI_AS_Attendance as _Attendance
{
  key session_uuid          as SessionUUID,
      course_uuid           as CourseUUID,
      session_date          as SessionDate,
      topic                 as Topic,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,

      _Course,
      _Attendance
}
