@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Search Help For Time Bucket'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZVH_TIME_BUCKET
  as select from ZVT_TIME_BUCKETS
{
       @UI.hidden: true
  key  low_sec,
       @UI.hidden: true
       high_sec,
       label as labels
}
