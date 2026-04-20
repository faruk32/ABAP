@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Definition View of Death Summary'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZDEATH_I_SUMM
  as select from zdeath_summ
{
  key patient_code        as PatientCode,
      patient_name        as PatientName,
      age                 as Age,
      sex                 as Sex,
      bed_num             as BedNum,
      address             as Address,
      admitted_on         as AdmittedOn,
      admitted_at         as AdmittedAt,
      expired_on          as ExpiredOn,
      expired_at          as ExpiredAt,
      consultant          as Consultant,
      ref_doctor          as RefDoctor,
      death_cause         as DeathCause,
      terminal_events     as TerminalEvents,
      admission_cause     as AdmissionCause,
      admission_cause1    as AdmissionCause1,
      referral            as Referral,
      pulse               as Pulse,
      blood_pressure      as BloodPressure,
      temperature         as Temperature,
      respiratory_rate    as RespiratoryRate,
      saturation          as Saturation,
      gcs                 as Gcs,
      consciousness       as Consciousness,
      others              as Others,
      case_brief          as CaseBrief,
      case_brief1         as CaseBrief1,
      hosp_course         as HospCourse,
      hosp_course1        as HospCourse1,
      remarks             as Remarks,
      med_off_sign        as MedOffSign,
      med_off_date        as MedOffDate,
      med_off_time        as MedOffTime,
      consultant_off_sign as ConsultantOffSign,
      consultant_date     as ConsultantDate,
      consultant_time     as ConsultantTime,
      attachment          as Attachment,
      mimetype            as Mimetype,
      filename            as Filename,
      zcreatedby          as Zcreatedby,
      zcreatedat          as Zcreatedat,
      zchangedby          as Zchangedby,
      zlcllastchanged     as Zlcllastchanged,
      zlastchanged        as Zlastchanged
}
