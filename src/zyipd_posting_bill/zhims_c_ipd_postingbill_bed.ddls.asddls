@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for IPD Posting bill Bed- item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_C_IPD_POSTINGBILL_BED
  provider contract transactional_query
  as projection on ZHIMS_I_IPD_POSTINGBILL_BED
{
      // No need to use this CDS anymore *** RAJIB *** 21-01-2025
  key PatientId,
  key IpdBill,
  key ItmNo,
      IpdPack,
      BedAssigned,
      BedCharged,
      FromDt,
      ToDt,
      @Semantics.quantity.unitOfMeasure: 'Quan'
      Quanty,
      @Semantics.amount.currencyCode: 'Cuky'
      Charge,
      @Semantics.amount.currencyCode: 'Cuky'
      Amount,
      Cuky,
      Quan,
      Zcreatedby,
      Zchngdby,
      Zlcllastchanged,
      Zlastchanged
      /* Associations */
      //    _FBILL_HDR: redirected to parent ZHIMS_C_IPD_POSTINGBILL_HDR
}
