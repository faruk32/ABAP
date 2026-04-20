@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'basic view for report delivery service'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zhims_i_opd_rdel_service
  as select from zservices
  association to parent ZHIMS_I_OPD_RDEL_HDR as _parent on $projection.OpdId = _parent.ZbillNo
{
  key opd_id        as OpdId        ,
  key payer         as Payer        ,
  key slno          as Slno         ,
      payeruhid     as Payeruhid    ,
      so            as So           ,
      soitem        as Soitem       ,
      patient_id    as PatientId     ,
      ser_pack      as SerPack       ,
      sermatnr      as Sermatnr      ,
      sermtart      as Sermtart      ,
      book_dt       as BookDt        ,

      zdelivered    as Zdelivered    ,
      zdeltime      as Zdeltime      ,
      refundstatus  as Refundstatus  ,
      zllastchanged as Zllastchanged ,
      zlastchanged  as Zlastchanged  ,
      _parent
}
