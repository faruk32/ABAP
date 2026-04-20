@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CLOSING STOCK QUAN'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_CLOSING_STOCK
  as select from I_MaterialStock_2
{
  key Material,
  key Plant,
  key MaterialBaseUnit,
  key MatlDocLatestPostgDate,
      //  key MatlDocLatestPostgDate                 as PostingDate,
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      sum (   MatlWrhsStkQtyInMatlBaseUnit ) as total

}
group by
  MatlDocLatestPostgDate,
  Material,
  Plant,
  MaterialBaseUnit
//  MatlDocLatestPostgDate
