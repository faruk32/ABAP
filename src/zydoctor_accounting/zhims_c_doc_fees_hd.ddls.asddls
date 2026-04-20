@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View OF ZHIMS_I_DOC_FEES_HD'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_DOC_FEES_HD
  provider contract transactional_query as projection on ZHIMS_I_DOC_FEES_HD
{
    key uuid,
    fromdate,
    todate,
    opdflag,
    ipdflag,
    zcreatedby,
    zcreatedat,
    zchangedby,
    zlcllastchanged,
    zlastchanged,
    /* Associations */
    _feesitem : redirected to composition child ZHIMS_C_DOC_FEES_ITEM
}
