@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH for IPD package sub bill head'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity YVH_IPD_SUB_BILL_HEAD
  as select from ZI_FBILL_HEAD
{
      @UI.hidden: true
  key Mtart,
      @UI.hidden: true
  key Billhead,
      @UI.hidden: true
      Matnr,
      @UI.hidden: true
      Matdesc,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      Subbillhead,
      @UI.hidden: true
      Name
      /* Associations */
      //      _child
}
