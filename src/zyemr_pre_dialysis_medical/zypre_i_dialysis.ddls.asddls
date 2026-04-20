@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view of Pre Dialysis Medical'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZYPRE_I_DIALYSIS
  as select from ZYPRE_DIALYSIS as dialysis
  composition [0..*] of ZYPRE_I_ORDERS as _Orders
{
  key dialysis.zuuid           as Zuuid,
  key dialysis.adm_id          as AdmId,
      dialysis.patient_id      as PatientId,
      dialysis.patient_name    as PatientName,
      dialysis.age             as Age,
      dialysis.sex             as Sex,
      dialysis.consultant      as Consultant,
      dialysis.zdate           as Zdate,
      dialysis.chief_comp      as ChiefComp,
      dialysis.rev_system      as RevSystem,
      dialysis.pain_scr        as PainScr,
      dialysis.rea_adm         as ReaAdm,
      dialysis.doc_nm          as DocNm,
      dialysis.date1           as Date1,
      dialysis.time1           as Time1,
      dialysis.attachment      as Attachment,
      dialysis.mimetype        as Mimetype,
      dialysis.filename        as Filename,
      dialysis.zcreatedby      as Zcreatedby,
      dialysis.zcreatedat      as Zcreatedat,
      dialysis.zchangedby      as Zchangedby,
      dialysis.zlcllastchanged as Zlcllastchanged,
      dialysis.zlastchanged    as Zlastchanged,
      _Orders
}
