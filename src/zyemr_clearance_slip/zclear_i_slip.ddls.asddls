@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Definition View of Clear Slip'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZCLEAR_I_SLIP
  as select from zclear_slip
{
  key zuid            as Zuid,
  key patientid       as Patientid,
      patientname     as Patientname,
      consultant      as Consultant,
      alloc_bed       as AllocBed,
      payer           as payer,
      discharge       as discharge,
      zdate           as zdate,
      ztime           as ztime,
      path_sig        as PathSig,
      path_date       as PathDate,
      path_time       as PathTime,
      radio_sig       as RadioSig,
      radio_date      as RadioDate,
      radio_time      as RadioTime,
      cadio_sig       as CadioSig,
      cadio_date      as CadioDate,
      cadio_time      as CadioTime,
      pham_sig        as PhamSig,
      pham_date       as PhamDate,
      pham_time       as PhamTime,
      other_sig       as OtherSig,
      other_date      as OtherDate,
      other_time      as OtherTime,
      billing_sig     as billingsig,
      billing_date    as billingdate,
      billing_time    as billingtime,
      ward            as ward,
      bill_dept       as billdept,
      attachment      as Attachment,
      mimetype        as Mimetype,
      filename        as Filename,
      zcreatedby      as Zcreatedby,
      zcreatedat      as Zcreatedat,
      zchangedby      as Zchangedby,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged
}
