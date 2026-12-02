@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sesiones por curso (auxiliar)'
define view entity ZI_AS_CourseSessions
  as select from zas_sesion
{
  key course_uuid as CourseUUID,

      cast( count(*) as abap.int4 ) as SessionsCount
}
group by
  course_uuid
