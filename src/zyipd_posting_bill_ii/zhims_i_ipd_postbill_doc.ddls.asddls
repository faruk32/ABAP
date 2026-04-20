@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for ZIPD_DOC_ITEM'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_POSTBILL_DOC
  as select from zipd_doc_item
  association to parent ZHIMS_I_IPD_POSTBILL_HD as _HDR on  $projection.patient_id = _HDR.patient_id
                                                        and $projection.adm_id     = _HDR.adm_id

{
  key patient_id,
  key adm_id,
  key vdate,
  key itemno,
      doc_visit_id,
      docreg,
      doc_name,
      doctype,
      @EndUserText.label: 'Doctor Visit Date'
      sdate,
      vtime,
      cuky,
      @Semantics.amount.currencyCode: 'cuky'
      charge,
      appvd,
      nappvd,
      cancle,
      cancel_rsn,
      calremarks,
      display,
      zadd,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      _HDR
}
