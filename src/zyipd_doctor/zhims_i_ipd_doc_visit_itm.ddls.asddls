@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for IPD Doctor Visit'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_DOC_VISIT_ITM
  as select from zipd_doc_item
  association to parent ZHIMS_I_IPD_DOC_VISIT as _hdr on  $projection.patient_id = _hdr.patient_id
                                                      and $projection.adm_id     = _hdr.adm_id
                                                      and $projection.vdate      = _hdr.vdate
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
      //      stime,
      cuky,
      @Semantics.amount.currencyCode: 'cuky'
      charge,
      appvd,
      nappvd,
      cancle,
      cancel_rsn,
      calremarks,
      candt,
      cancelby,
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
      _hdr
}
