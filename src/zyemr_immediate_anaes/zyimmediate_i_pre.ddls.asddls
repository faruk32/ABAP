@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Definition View of Pre Anaesthetic'
@Metadata.ignorePropagatedAnnotations: true

define root view entity ZYIMMEDIATE_I_PRE
  as select from zyimmediate_pre
{
  key zuuid           as Zuuid,
  key adm_id          as AdmId,
      patient_id      as PatientId,
      patient_name    as PatientName,
      age             as Age,
      sex             as Sex,
      consultant      as Consultant,
      adm_date        as AdmDate,
      medical         as Medical,
      vital           as Vital,
      bp              as Bp,
      hr              as Hr,
      room            as Room,
      tem             as Tem,
      height          as Height,
      weight          as Weight,
      asa             as Asa,
      allergy         as Allergy,
      pre_medi        as PreMedi,
      effect          as Effect,
      invest          as Invest,
      anaesthetic     as Anaesthetic,
      name            as Name,
      sig             as Sig,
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
