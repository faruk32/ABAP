@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Not Consumable material'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
/*+[hideWarning] { "IDS" : [ "KEY_CHECK" ]  } */
define view entity YVH_NOT_CON_MATE
  as select from ZMIS_PATIENT_MEDICINE_TRAIL
  association [1] to zipd_adm as _adm on  $projection.ZpatientId = _adm.patient_id
                                      and $projection.admid      = _adm.adm_id
{
//  key _adm.mandt     as client,
  key ZpatientId,
  key ZpharBillNo,
  key Stlocation,
  key ItmNo,
      //  key ExpDt,
      INPNO          as admid,
      _adm.payer     as payer,
      _adm.payerid   as payerid,
      _adm.payeruhid as Payername,
      DrugBatch,
      Drugdes,
      @Semantics.amount.currencyCode: 'cukyfield'
      MRP,
      @Semantics.quantity.unitOfMeasure :'UnitField'
      Zqty,
      @Semantics.amount.currencyCode: 'cukyfield'
      amount,
      @Semantics.amount.currencyCode: 'cukyfield'
      DisAmt,
      @Semantics.amount.currencyCode: 'cukyfield'
      rfndamt,
      @Semantics.quantity.unitOfMeasure :'UnitField'
      RfndQty,
      @Semantics.amount.currencyCode: 'cukyfield'
      case when rfndamt is not initial
      then (amount - rfndamt)
      else amount
      end            as AdjAmt,
      CukyField,
      UnitField,
      _rfnd,
      _adm

}
