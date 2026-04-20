@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for OPD Doctor Service'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_ZOPD_DOC_SER as select from zopd_doc_ser
association to parent ZHIMS_I_ZOPD_DOC_PRESC as _presc on $projection.opd_bill = _presc.Opdbill
{
  key opd_bill ,
  key slno,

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
  
      zllastchanged,
      zlastchanged,
    _presc
}
