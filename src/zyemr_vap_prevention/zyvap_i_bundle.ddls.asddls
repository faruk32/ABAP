@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View of Vap Prevention Bundle Order'
@Metadata.ignorePropagatedAnnotations: true

define root view entity ZYVAP_I_BUNDLE
 as select from ZYVAP_PREVENTION as vap
 composition [0..*] of ZYVAP_I_ORDER as _Orders
{
  key vap.zuuid           as Zuuid,
  key vap.patient_code    as PatientCode,
      vap.patient_id      as PatientId,
      vap.patient_name    as PatientName,
      vap.age             as Age,
      vap.sex             as Sex,
      vap.consultant      as Consultant,
      vap.zdate           as Zdate,
      vap.ztime           as Ztime,
      vap.int_date        as IntDate,
      vap.ext_date        as ExtDate,
      vap.ven_date        as VenDate,
      vap.dis_date        as DisDate,
      vap.hand            as Hand,
      vap.asphi           as Asphi,
      vap.cuff            as Cuff,
      vap.doc_nm          as DocNm,
      vap.attachment      as Attachment,
      vap.mimetype        as Mimetype,
      vap.filename        as Filename,
      vap.zcreatedby      as Zcreatedby,
      vap.zcreatedat      as Zcreatedat,
      vap.zchangedby      as Zchangedby,
      vap.zlcllastchanged as Zlcllastchanged,
      vap.zlastchanged    as Zlastchanged,
      _Orders // Make association public
}
