@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View Doctor Visitor Item'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZHIMS_C_IPD_DOC_VISIT_ITM
  as projection on ZHIMS_I_IPD_DOC_VISIT_ITM
{
      @Search.defaultSearchElement: true
  key patient_id,
  key adm_id,
  key vdate,
  key itemno,

      doc_visit_id,
      docreg,
      doc_name,
      doctype,
      sdate,
      vtime,
//      stime,
      @Consumption.filter.defaultValue: 'INR'
      cuky,
      @Semantics.amount.currencyCode: 'cuky'
      charge,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'zvh_approved', element: 'value_low'},
      distinctValues: true, useForValidation: true}]
      @EndUserText.label: 'Approved'
      @UI.hidden: true
      appvd,
      @UI.hidden: true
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
      /* Associations */
      _hdr : redirected to parent ZHIMS_C_IPD_DOC_VISIT
}
