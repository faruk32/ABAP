@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pharmacy: Refund Item Base View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define view entity ZHIMS_I_zphar_rfnd_item
  as select from zphar_rfnd_item
  association to parent ZHIMS_I_zphar_rfnd as _phar_rfnd_hdr on  $projection.Zrefund     = _phar_rfnd_hdr.Zrefund
                                                             and $projection.ZrfndBillNo = _phar_rfnd_hdr.zrfndBillNo
{
  key zphar_rfnd_item.item_no         as ItemNo,
  key zphar_rfnd_item.zrefund         as Zrefund,
  key zphar_rfnd_item.zrfnd_bill_no   as ZrfndBillNo, // Pharmacy Bill No
      zphar_rfnd_item.zpatient_id     as ZpatientId, // IPD Admission No

      @Semantics.amount.currencyCode: 'cuky'
      zphar_rfnd_item.amount          as Amount,
      zphar_rfnd_item.drug            as Drug,
      zphar_rfnd_item.drugdes         as DRUGDES,
      zphar_rfnd_item.batch           as Batch,
      zphar_rfnd_item.exp_date        as ExpDate,
      @Semantics.amount.currencyCode: 'cuky'
      zphar_rfnd_item.zrate           as Zrate,
      zphar_rfnd_item.unit_field      as UnitField,
      @Semantics.quantity.unitOfMeasure: 'UnitField'
      zphar_rfnd_item.max_rfnd_qty    as MaxRfndQty,
      @Semantics.quantity.unitOfMeasure: 'UnitField'
      zphar_rfnd_item.rfnd_qty        as RfndQty,
      @Semantics.quantity.unitOfMeasure: 'UnitField'
      zphar_rfnd_item.alrdy_rfnd_qty  as alrdy_rfnd_qty,
      zphar_rfnd_item.disc            as Disc,
      zphar_rfnd_item.cuky            as Cuky,
      zphar_rfnd_item.stdrefundno     as stdrefundno,
      zphar_rfnd_item.hiderefund as hiderefund,
      zphar_rfnd_item.refundstatus    as refundststus,
      @Semantics.user.createdBy: true
      zphar_rfnd_item.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zphar_rfnd_item.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      zphar_rfnd_item.zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zphar_rfnd_item.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zphar_rfnd_item.zlastchanged    as Zlastchanged,

      _phar_rfnd_hdr


}
