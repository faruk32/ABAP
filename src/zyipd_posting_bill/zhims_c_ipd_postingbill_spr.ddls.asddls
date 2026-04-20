@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for IPD Posting bill SPR item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_C_IPD_POSTINGBILL_SPR 
   as projection on ZHIMS_I_IPD_POSTINGBILL_SPR
{
// No need to use this CDS anymore *** RAJIB *** 21-01-2025
    key PatientId,
    key IpdBill,
    key ItmNo,
    ServiceReq,
    Zcreatedby,
    Zchngdby,
    Zlcllastchanged,
    Zlastchanged
    /* Associations */
//    _FBILL_HDR: redirected to parent ZHIMS_C_IPD_POSTINGBILL_HDR
}
