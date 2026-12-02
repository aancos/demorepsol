@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Asistencia'
@Metadata.allowExtensions: true
define view entity ZC_AS_Attendance
  as projection on ZI_AS_Attendance
{
  key AttendanceUUID,
      SessionUUID,
      CourseUUID,
      StudentUUID,
      StudentID,
      StudentName,
      Status,
      StatusText,
      StatusCriticality,
      Remarks,
      LocalLastChangedAt,

      _Session : redirected to parent ZC_AS_Session,
      _Course  : redirected to ZC_AS_Course
}
