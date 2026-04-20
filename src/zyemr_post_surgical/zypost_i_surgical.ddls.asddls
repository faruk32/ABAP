@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Definition View of Post Surgical'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZYPOST_I_SURGICAL
  as select from zypost_surgical
{
  key zuuid           as Zuuid,
  key patient_code    as PatientCode,
      patient_id      as PatientId,
      patient_name    as PatientName,
      age             as Age,
      sex             as Sex,
      consultant      as Consultant,
      post_operative  as PostOperative,
      wound           as Wound,
      special_patient as SpecialPatient,
      nutrition       as Nutrition,
      when_start      as WhenStart,
      special_refer   as SpecialRefer,
      yes_no          as YesNo,
      any_other       as AnyOther,
      surgeon         as Surgeon,
      zdate           as Zdate,
      ztime           as Ztime,
      attachment      as Attachment,
      mimetype        as Mimetype,
      filename        as Filename,
      zcreatedby      as Zcreatedby,
      zcreatedat      as Zcreatedat,
      zchangedby      as Zchangedby,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged
}
