@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'STOCK QUAN'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_STOCK_QUANTITY
  as select from I_MaterialStock_2 as _iMat
  //  *****************************************************************
  //  location wise fiteration added on 16.10.2025
  //  *****************************************************************
    inner join   ZC_Userlocation   as uloc on uloc.user_cb      = $session.user
                                           and(
                                             (
                                               uloc.Loc         = _iMat.Plant
                                             )
                                             or

                                             (
                                               uloc.Loc         = ''
                                               and(

                                                 _iMat.Plant    = 'KL01'
                                                 or _iMat.Plant = 'SL01'
                                               )
                                             )
                                           )
  //     **************************************************************
{
  key _iMat.Material,
  key _iMat.Plant,
  key _iMat.StorageLocation,
  key _iMat.Batch,
  key _iMat.MaterialBaseUnit,
//  key uloc.Location ,

      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      sum (   _iMat.MatlWrhsStkQtyInMatlBaseUnit ) as total
      //      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      //      MatlCnsmpnQtyInMatlBaseUnit,
      //      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      //      MatlStkIncrQtyInMatlBaseUnit,
      //      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      //      MatlStkDecrQtyInMatlBaseUnit,
      //      /* Associations */


}
group by
  _iMat.Material,
  _iMat.Plant,
  _iMat.StorageLocation,
  _iMat.Batch,
  _iMat.MaterialBaseUnit,
  uloc.Location
  
  
  
  
  
  
