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

define view entity ZHIMS_C_CLINIC_BOOK
  as projection on zhims_i_clinicz_book
  association [1] to I_Currency as _currency on $projection.cuky_field = _currency.Currency


{

  key opd_id,
      @UI.hidden: true
  key slno,
  key payer,
  key payeruhid,
      docmatnr,
      so,
      soitem,
      @Search.defaultSearchElement: true
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_I_PATIENT_REG', element: 'zpatient_id' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      patient_id,
      patlocation,
      //      location,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_BOOKING_TY', element: 'value_low' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      booking_type,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_BOOKING_CATE', element: 'Bookcate' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      book_cat,
      //               @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_docslot', element: 'Selectdays' },
      //            additionalBinding: [
      //            {localElement: 'doctype', element: 'Type', usage: #FILTER},
      //            {localElement: 'docname', element: 'Docname', usage: #FILTER},
      //            {localElement: 'spec', element: 'Description', usage: #FILTER},
      //            {localElement: 'doctor_slot', element: 'SLOT', usage: #FILTER}
      //            ], useForValidation: true }]
      book_date,
      @UI.hidden: true
      week_days,

      //      @Consumption.valueHelpDefinition: [{entity: { name: 'yvh_opd_cb_spec', element: 'spec' },
      //      additionalBinding: [
      //
      //      {localElement: 'book_date', element: 'Zbookdate', usage: #FILTER}
      //
      //      ], useForValidation: true }]
      //
      //      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_SPECIALIZATIONTEXT', element: 'Description' } }]
      @Consumption.filter: {  multipleSelections: true, selectionType: #SINGLE}
      spec,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_CLINICTYPE', element: 'value_low' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      clinic_type,
      doctype,
      @Consumption.valueHelpDefinition: [{entity: { name: 'yvh_opd_cb_spec', element: 'docname' },
      additionalBinding: [

      {localElement: 'spec', element: 'spec', usage: #FILTER},
            {localElement: 'book_date', element: 'Zbookdate', usage: #FILTER},
            {localElement: 'patlocation', element: 'Location', usage: #FILTER}

      ], useForValidation: true }]

      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      docname,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DOCSLOT', element: 'SLOT' },
       additionalBinding: [
      {localElement: 'spec', element: 'Description', usage: #FILTER},
      {localElement: 'book_date', element: 'Selectdays', usage: #FILTER},
      {localElement: 'doctorid', element: 'Docid', usage: #RESULT},
      {localElement: 'docname', element: 'Docname', usage: #FILTER}
      ]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      doctor_slot,
      @UI.hidden: true
      doctorid,
      //      fromtime,
      //      totime,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_TELEBOOKING', element: 'TeleBooking' },
      additionalBinding: [
                         { localElement: 'docname', element: 'Docname' , usage: #FILTER_AND_RESULT },
                         { localElement: 'doctorid', element: 'Docid' , usage: #FILTER_AND_RESULT },
                         { localElement: 'spec', element: 'Description' , usage: #FILTER_AND_RESULT },
                         { localElement: 'book_date', element: 'Selectdays' , usage: #FILTER_AND_RESULT },
                         {localElement: 'doctor_slot', element: 'SLOT', usage: #RESULT}
      //                         { localElement: 'totime', element: 'totime' , usage: #RESULT }
                          ]}]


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
      /* Associations */
      @Search.defaultSearchElement: true
      _parent : redirected to parent ZHIMS_C_OPD_BILL,
      _currency

}
