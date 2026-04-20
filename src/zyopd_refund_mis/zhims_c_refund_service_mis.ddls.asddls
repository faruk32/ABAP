@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view of service'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZHIMS_C_REFUND_SERVICE_MIS
  as projection on ZHIMS_I_REFUND_SERVICE_MIS
{


  key opd_id,
  @UI.hidden: true
  key slno,
//  @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SER_MAT', element: 'payer' },
//      additionalBinding: [{ localElement: 'sermatnr' , element: 'Material', usage: #FILTER},
//                           { localElement: 'ser_pack' , element: 'MaterialDescription', usage: #FILTER },
//                           { localElement: 'sermtart' , element: 'ProductGroup', usage: #FILTER },
//                           {localElement: 'charge' , element: 'rate', usage: #FILTER }
//                           ]}]
//      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
 @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_ITEM', element: 'payer' },
      additionalBinding: [
      {localElement: 'ser_pack', element: 'matdesc', usage: #FILTER},
      {localElement: 'sermatnr', element: 'matnr', usage: #FILTER},
      {localElement: 'sermtart', element: 'matgrp', usage: #FILTER}
    
      ], useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key payer,
  payeruhid,
  so,
  soitem,
      @Search.defaultSearchElement: true
      patient_id,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_ITEM', element: 'matdesc' },
      additionalBinding: [
      {localElement: 'payer', element: 'payer', usage: #RESULT},
      {localElement: 'sermatnr', element: 'matnr', usage: #RESULT},
//      {localElement: 'charge', element: 'rate', usage: #RESULT},
//      {localElement: 'cuky_field', element: 'cuky_field', usage: #RESULT},
      {localElement: 'sermtart', element: 'matgrp', usage: #FILTER_AND_RESULT}
    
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
      refundstatus,
      zllastchanged,
      zlastchanged,
      @Search.defaultSearchElement: true
      _parent : redirected to parent ZHIMS_C_REFUND_HDR_MIS
} where refundstatus = 'REFUND'
