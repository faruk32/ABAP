@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View of Cauti Prevention Bundle'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZYCAUTI_I_BUNDLE
  as select from ZYCAUTI_BUNDLE as bundle
  composition [0..*] of ZYCAUTI_I_ORDER as _Orders
{
  key bundle.zuuid           as Zuuid,
  key bundle.patient_code    as PatientCode,
      bundle.patient_id      as PatientId,
      bundle.patient_name    as PatientName,
      bundle.age             as Age,
      bundle.sex             as Sex,
      bundle.consultant      as Consultant,
      bundle.zdate           as Zdate,
      bundle.ztime           as Ztime,
      bundle.date_cath       as DateCath,
      bundle.time_cath       as TimeCath,
      bundle.cath_type       as CathType,
      bundle.date_insert     as DateInsert,
      bundle.shift_insert    as ShiftInsert,
      bundle.no_days         as NoDays,
      bundle.cath_indicat    as CathIndicat,
      bundle.hand            as Hand,
      bundle.article         as Article,
      bundle.urethral        as Urethral,
      bundle.catheter        as Catheter,
      bundle.allow_urine     as AllowUrine,
      bundle.attachment      as Attachment,
      bundle.mimetype        as Mimetype,
      bundle.filename        as Filename,
      zcreatedby      as Zcreatedby,
      zcreatedat      as Zcreatedat,
      zchangedby      as Zchangedby,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged,
      _Orders // Make association public
}
