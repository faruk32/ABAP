@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View for Patient Information'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZPATIENT_I_INFO
  as select from zipd_adm       as patient
    inner join   zpat_info_date as pt_date on  pt_date.patient_id = patient.patient_id
                                           and pt_date.adm_id     = patient.adm_id
  composition [0..*] of ZDAILY_I_CLINICAL as _DailyClinical
{
  key pt_date.patient_id      as PatientID,
  key pt_date.entry_date      as EntryDate,
      pt_date.adm_id          as InpNum,
      pt_date.full_name       as Name,
      pt_date.zage            as Age,
      pt_date.zgender         as Sex,
      pt_date.uhid            as UHID,
      pt_date.adm_under       as UnderDr,
      pt_date.nurse_sign_m    as NurseSignMorning,
      pt_date.nurse_sign_e    as NurseSignEvening,
      pt_date.nurse_sign_n    as NurseSignNight,
      pt_date.attachment,
      pt_date.mimetype,
      pt_date.filename,
      @Semantics.user.createdBy: true
      pt_date.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      pt_date.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      pt_date.zchangedby      as Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      pt_date.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      pt_date.zlastchanged    as Zlastchanged,

      _DailyClinical
}
