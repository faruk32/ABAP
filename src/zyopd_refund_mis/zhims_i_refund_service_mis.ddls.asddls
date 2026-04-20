@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of service'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_REFUND_SERVICE_MIS
  as select from zservices
  association to parent ZHIMS_I_REFUND_HDR_MIS as _parent on 
                                                    $projection.payer = _parent.payer
                                                    and $projection.opd_id = _parent.opd_bill

{
      //  key patient_id,
  key opd_id,
  key slno,
  key payer,
  payeruhid,
  so,
  soitem,
      patient_id,
      ser_pack,
      sermatnr,
      sermtart,
      book_dt,
      @Consumption.valueHelpDefinition: [{ entity:{ name:'I_Currency' , element: 'Currency'}}]
      cuky_field,
      @Semantics.quantity.unitOfMeasure: 'quan'
      quanty,
      quan,
      @Semantics.amount.currencyCode: 'cuky_field'
      charge,
//      @Semantics.amount.currencyCode: 'cuky_field'
      disc,
      @Semantics.amount.currencyCode: 'cuky_field'
      amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      doctor_pymt,
      @Semantics.amount.currencyCode: 'cuky_field'
      totaldoc_pymt,
      remarks,
      refundstatus,
      zllastchanged,
      zlastchanged,
     
      _parent
}
