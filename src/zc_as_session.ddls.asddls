@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sesion'
@Metadata.allowExtensions: true
define view entity ZC_AS_Session
  as projection on ZI_AS_Session
{
  key SessionUUID,
      CourseUUID,
      SessionDate,
      Topic,
      LocalLastChangedAt,

      _Course     : redirected to parent ZC_AS_Course,
      _Attendance : redirected to composition child ZC_AS_Attendance
}
