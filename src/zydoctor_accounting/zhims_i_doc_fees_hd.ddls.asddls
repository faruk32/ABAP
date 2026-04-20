@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for ZDOC_FEES_HD'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_DOC_FEES_HD
  as select from zdoc_fees_hd
    composition [*] of ZHIMS_I_DOC_FEES_ITEM as _feesitem
{
  key uuid,
      fromdate,
      todate,
      opdflag,
      ipdflag,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      _feesitem
}
