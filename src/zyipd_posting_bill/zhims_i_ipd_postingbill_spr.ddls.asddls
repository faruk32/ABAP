@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BV IPD Posting bill serpack req- item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_POSTINGBILL_SPR
  as select from zipd_pobill_spr
  association to parent ZHIMS_I_IPD_POSTINGBILL_HDR as _FBILL_HDR on $projection.PatientId=_FBILL_HDR.PatientId
                                                               and $projection.IpdBill  = _FBILL_HDR.IpdBill
{
// No need to use this CDS anymore *** RAJIB *** 21-01-2025
  key patient_id      as PatientId,
  key ipd_bill        as IpdBill,
  key itm_no          as ItmNo,
      service_req     as ServiceReq,
      zcreatedby      as Zcreatedby,
      zchngdby        as Zchngdby,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged,
      _FBILL_HDR
}
