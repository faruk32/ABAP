@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Definition View of Medical Certificate 2'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZYMEDICAL_I_CRT
  as select from zymedical_crt
{
  key patient_code    as PatientCode,
      patient_name    as PatientName,
      sex             as Sex,
      resident        as Resident,
      under           as Under,
      date_frm        as DateFrm,
      date_to         as DateTo,
      died            as Died,
      time            as Time,
      cmp_year        as CmpYear,
      age_mnth        as AgeMnth,
      age_day         as AgeDay,
      age_hr          as AgeHr,
      due_cons_a      as DueConsA,
      due_cons_b      as DueConsB,
      due_cons_c      as DueConsC,
      interval_dth    as IntervalDth,
      use_office      as UseOffice,
      death_yes_no    as DeathYesNo,
      verif_date      as VerifDate,
      doctor          as Doctor,
      date1           as Date1,
      time1           as Time1,
      attachment      as Attachment,
      mimetype        as Mimetype,
      filename        as Filename,
      zcreatedby      as Zcreatedby,
      zcreatedat      as Zcreatedat,
      zchangedby      as Zchangedby,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged
}
