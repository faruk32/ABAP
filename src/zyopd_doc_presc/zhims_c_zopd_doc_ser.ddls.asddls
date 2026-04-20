@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for OPD Doctor Service'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZOPD_DOC_SER
  
  as projection on ZHIMS_I_ZOPD_DOC_SER
{
    
  key opd_bill,
  @UI.hidden: true
  key slno,
//  @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SER_MAT', element: 'payer' },
//      additionalBinding: [{ localElement: 'sermatnr' , element: 'Material', usage: #FILTER},
//                           { localElement: 'ser_pack' , element: 'MaterialDescription', usage: #FILTER },
//                           { localElement: 'sermtart' , element: 'ProductGroup', usage: #FILTER },
//                           {localElement: 'charge' , element: 'rate', usage: #FILTER }
//                           ]}]
//      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}

 @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAYER_RATE_ITEM', element: 'payer' },
      additionalBinding: [
      {localElement: 'ser_pack', element: 'matdesc', usage: #FILTER},
      {localElement: 'sermatnr', element: 'matnr', usage: #FILTER},
      {localElement: 'sermtart', element: 'matgrp', usage: #FILTER}
    
      ], useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  
  so,
  soitem,
      @Search.defaultSearchElement: true
      patient_id,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZYVH_OPD_DOCTOR', element: 'MaterialDescription' },
      additionalBinding: [
      {localElement: 'sermatnr', element: 'Material', usage: #RESULT},
      {localElement: 'sermtart', element: 'ProductGroup', usage: #RESULT}
      ], useForValidation: true}]
      
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ser_pack,
//      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'matnr' },
//      additionalBinding: [
//      {localElement: 'sermatnr', element: 'matnr', usage: #RESULT},
//      {localElement: 'sermtart', element: 'ProductGroup', usage: #RESULT}
//      ], useForValidation: true}]
//      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      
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
      @UI.hidden: true
      doctor_pymt,
      @Semantics.amount.currencyCode: 'cuky_field'
      @UI.hidden: true
      totaldoc_pymt,
      @UI.multiLineText: true
      remarks,
  
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    zllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    zlastchanged,
    /* Associations */
    _presc : redirected to parent ZHIMS_C_ZOPD_DOC_PRESC
}
