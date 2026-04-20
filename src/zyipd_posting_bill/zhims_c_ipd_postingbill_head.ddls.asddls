@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for IPD Posting bill head- item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_POSTINGBILL_HEAD
  as projection on ZHIMS_I_IPD_POSTINGBILL_HEAD
{
  key PatientId,
  key IpdBill,
  key ItmNo,
      IpdPack,
      @UI.hidden: true
      BillHead,
      @UI.hidden: true
      BillSubhead,
      @Semantics.amount.currencyCode: 'Cuky'
      Amount,
      @UI.hidden: true
      PackageLimit,
      @UI.hidden: true
      Limit,
      DiscountPer,
      @Semantics.amount.currencyCode: 'Cuky'
      DiscountRs,
      @Semantics.amount.currencyCode: 'Cuky'
      NetAmount,
      @Consumption.valueHelpDefinition: [{entity: { name: 'I_CURRENCY', element: 'Currency' }}]
      Cuky,
      ServiceCharge,
      Zcreatedby,
      Zchngdby,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _FBILL_HDR : redirected to parent ZHIMS_C_IPD_POSTINGBILL_HDR

}
where
  IpdPack is not initial
