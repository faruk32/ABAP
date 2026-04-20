@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Clinic Book'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZHIMS_C_REFUND_CLINICZ_MIS
  as projection on ZHIMS_I_REFUND_CLINICZ_MIS
  association [1] to I_Currency as _currency on $projection.cuky_field = _currency.Currency
{

  key opd_id,
  @UI.hidden: true
  key slno,
  key payer,
  payeruhid,
  so,
  soitem,
      @Search.defaultSearchElement: true
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_I_PATIENT_REG', element: 'zpatient_id' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      patient_id,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_BOOKING_TY', element: 'value_low' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      booking_type,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_BOOKING_CATE', element: 'Bookcate' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      book_cat,
      book_date,
             @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_docslot', element: 'Selectdays' },
            additionalBinding: [
            {localElement: 'doctype', element: 'Type', usage: #FILTER},
            {localElement: 'docname', element: 'Docname', usage: #FILTER},
            {localElement: 'spec', element: 'Description', usage: #FILTER}
            ], useForValidation: true }]
      week_days,

      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DOCSLOT', element: 'Description' },
      additionalBinding: [
      {localElement: 'doctype', element: 'Type'  }, /*, usage: #FILTER},*/
      {localElement: 'docname', element: 'Docname', usage: #FILTER},
      {localElement: 'week_days', element: 'Selectdays', usage: #FILTER}
      ], useForValidation: true }]

      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      spec,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_CLINICTYPE', element: 'value_low' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      clinic_type,
      doctype,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DOCSLOT', element: 'Docname' },
       additionalBinding: [
      {localElement: 'spec', element: 'Description', usage: #FILTER},
      {localElement: 'week_days', element: 'Selectdays', usage: #FILTER},
      {localElement: 'fromtime', element: 'Ftime', usage: #RESULT},
      {localElement: 'totime', element: 'totime', usage: #RESULT}]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  
      docname,
//      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DOCSLOT', element: 'Docname' },
//       additionalBinding: [
//      {localElement: 'spec', element: 'Description', usage: #FILTER},
//      {localElement: 'week_days', element: 'Selectdays', usage: #FILTER},
//      {localElement: 'fromtime', element: 'Ftime', usage: #FILTER_AND_RESULT},
//      {localElement: 'totime', element: 'totime', usage: #FILTER_AND_RESULT}]}]
//      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
//      doctor_slot,
     doctorid,
      fromtime,
      totime,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_I_OPD_CTB', element: 'Ztelebookingid' },
      additionalBinding: [{ localElement: 'book_cat', element: 'book_cat' , usage: #RESULT },
                         { localElement: 'docname', element: 'docname' , usage: #RESULT },
                         { localElement: 'spec', element: 'spec' , usage: #RESULT },
                         { localElement: 'week_days', element: 'week_days' , usage: #RESULT },
                         { localElement: 'fromtime', element: 'fromtime' , usage: #RESULT },
                         { localElement: 'totime', element: 'totime' , usage: #RESULT }] }]
                     
                         
      tele_book_id,
      @Consumption.valueHelpDefinition: [{ entity:{ name:'I_Currency' , element: 'Currency'}}]
      @Consumption.filter.defaultValue: 'INR'
      cuky_field,
      @Semantics.amount.currencyCode: 'cuky_field'
      amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      charge,
     
      disc,
      @Semantics.amount.currencyCode: 'cuky_field'
      doctor_pymt,
      @Semantics.amount.currencyCode: 'cuky_field'
      doctornetfees,
      remarks,
      refundstatus,
      /* Associations */
      @Search.defaultSearchElement: true
      _parent : redirected to parent ZHIMS_C_REFUND_HDR_MIS,
      _currency
} where refundstatus = 'REFUND'
