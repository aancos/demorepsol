@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Curso'
@Metadata.allowExtensions: true
define root view entity ZC_AS_Course
  provider contract transactional_query
  as projection on ZI_AS_Course
{
  key CourseUUID,
      CourseID,
      CourseName,
      Description,
      Teacher,
      StartDate,
      EndDate,
      MinAttendance,
      LocalLastChangedAt,
      LastChangedAt,

      _Student : redirected to composition child ZC_AS_Student,
      _Session : redirected to composition child ZC_AS_Session
}
