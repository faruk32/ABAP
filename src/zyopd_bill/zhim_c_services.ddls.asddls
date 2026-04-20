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
define view entity ZHIM_C_SERVICES
  as projection on ZHIM_I_SERVICES
{


  key opd_id,
      @UI.hidden: true
  key slno,
  key payer,
  key payeruhid,
      so,
      soitem,
      @Search.defaultSearchElement: true
      patient_id,
      patlocation,
      //      location,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_SERVICE_BILL', element: 'MaterialDescription' },
      additionalBinding: [
      {localElement: 'sermatnr', element: 'Material', usage: #RESULT},
      {localElement: 'sermtart', element: 'ProductGroup', usage: #RESULT},
      {localElement: 'patlocation', element: 'PlantLocation', usage: #FILTER}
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
      doctorid,
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' },
      additionalBinding: [{ localElement: 'doctorid' , element: 'DoctorId' , usage: #RESULT  }] }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      doctorname,
      @UI.multiLineText: true
      remarks,
      cancel_rsn,
      refundstatus,
      refundedby,
      refunddate,
        refundtime,
      refundmode,
      refundrefno,
      cancelby,
      canceldate,
      canceltime,
      sendtolab,
      zllastchanged,
      zlastchanged,
      @Search.defaultSearchElement: true
      _parent : redirected to parent ZHIMS_C_OPD_BILL
}
