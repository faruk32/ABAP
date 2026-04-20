@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for ZPHRFND_PARTIAL'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_PHAR_REFUND_PARTIAL
  as select from zphrfnd_partial
  association to parent ZHIMS_I_zphar_rfnd as _phar_rfnd_hdr on  $projection.Zrefund     = _phar_rfnd_hdr.Zrefund
                                                             and $projection.Zrfndbillno = _phar_rfnd_hdr.zrfndBillNo
{
  key itemno          as Itemno,
  key zrefund         as Zrefund,
  key zrfndbillno     as Zrfndbillno,
      zpatientid      as Zpatientid,
      @Semantics.amount.currencyCode: 'cuky'
      amount          as Amount,
      drug            as Drug,
      drugdes         as Drugdes,
      batch           as Batch,
      expdate         as Expdate,
      @Semantics.amount.currencyCode: 'cuky'
      zrate           as Zrate,
      unitfield       as Unitfield,
      @Semantics.quantity.unitOfMeasure: 'UnitField'
      rfndqty         as Rfndqty,
      disc            as Disc,
      cuky            as Cuky,
      stdrefundno     as Stdrefundno,
      hiderefund      as Hiderefund,
      refundststus    as Refundststus,
      refunddate      as Refunddate,
      zcreatedby      as Zcreatedby,
      zcreatedat      as Zcreatedat,
      zchngdby        as Zchngdby,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged,
      _phar_rfnd_hdr
}
