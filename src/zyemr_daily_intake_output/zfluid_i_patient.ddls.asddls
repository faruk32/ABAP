@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View for Patient Information'
@Metadata.ignorePropagatedAnnotations: true

define root view entity zfluid_i_patient
  as select from zipd_adm      as patient
  inner join   zpatient_date as pt_date on pt_date.patientid = patient.patient_id
                                        and pt_date.adm_id = patient.adm_id
  composition [0..*] of zfluid_i_entry as _fluidentry
{
  key pt_date.patientid       as PatientID,
  key pt_date.entrydate       as EntryDate,
      pt_date.adm_id          as adm_id,
      pt_date.full_name       as Name,
      pt_date.zage            as Age,
      pt_date.zgender         as Sex,
      pt_date.uhid            as UHID,
      patient.adm_under       as UnderDr,
      pt_date.special_note    as SpecialNote,
      pt_date.nurse_sign_m    as NurseSignM,
      pt_date.nurse_sign_e    as NurseSignE,
      pt_date.nurse_sign_n    as NurseSignN,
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

      _fluidentry
}

