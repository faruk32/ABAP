@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Base View: IPD FBill: Srv Pkg Dtls'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_ZPACK_REQ_ITM
  as select from zpack_req_itm
  association to parent ZHIMS_I_ZIPD_FBILL_HDR as _FBILL_HDR on $projection.PatientId  = _FBILL_HDR.PatientId
 and $projection.IpdBill  = _FBILL_HDR.IpdBill
{
  key patient_id      as PatientId,
  key ipd_bill        as IpdBill,
  key itm_no          as ItmNo,
      service_req     as ServiceReq,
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
