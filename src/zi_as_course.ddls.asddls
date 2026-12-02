@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Curso'
define root view entity ZI_AS_Course
  as select from zas_curso
  composition [0..*] of ZI_AS_Student as _Student
  composition [0..*] of ZI_AS_Session as _Session
{
  key course_uuid           as CourseUUID,
      course_id             as CourseID,
      course_name           as CourseName,
      description           as Description,
      teacher               as Teacher,
      start_date            as StartDate,
      end_date              as EndDate,
      min_attendance        as MinAttendance,

      @Semantics.user.createdBy: true
      local_created_by      as LocalCreatedBy,
      @Semantics.systemDateTime.createdAt: true
      local_created_at      as LocalCreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,

      _Student,
      _Session
}
