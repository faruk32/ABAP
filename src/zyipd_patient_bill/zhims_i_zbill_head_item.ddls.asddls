@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Base View: IPD Final Bill: Bill Head Dtl'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_ZBILL_HEAD_ITEM
  as select from zbill_head_item
  association to parent ZHIMS_I_ZIPD_FBILL_HDR as _FBILL_HDR on  $projection.PatientId = _FBILL_HDR.PatientId
                                                             and $projection.IpdBill   = _FBILL_HDR.IpdBill
//                                                             and $projection.Amount   is not initial
{
  key patient_id      as PatientId,
  key ipd_bill        as IpdBill,
  key itm_no          as ItmNo,
      ipd_pack        as IpdPack,
      bill_head       as BillHead,
      bill_subhead    as BillSubhead,
      @Semantics.amount.currencyCode: 'Cuky'
      amount          as Amount,
      package_limit   as PackageLimit,
      limit           as Limit,
      discount_per    as DiscountPer,
      @Semantics.amount.currencyCode: 'Cuky'
      discount_rs     as DiscountRs,
      @Semantics.amount.currencyCode: 'Cuky'
      net_amount      as NetAmount,
      cuky            as Cuky,
      service_charge  as ServiceCharge,
      @Semantics.user.createdBy: true
      zcreatedby      as Zcreatedby,
      @Semantics.user.lastChangedBy: true
      zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged,
      _FBILL_HDR
}
