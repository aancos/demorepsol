@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Alumno'
@Metadata.allowExtensions: true
define view entity ZC_AS_Student
  as projection on ZI_AS_Student
{
  key StudentUUID,
      CourseUUID,
      StudentID,
      StudentName,
      Email,
      SessionsTotal,
      SessionsAttended,
      AttendancePct,
      AttendanceCriticality,
      LocalLastChangedAt,

      _Course : redirected to parent ZC_AS_Course
}
