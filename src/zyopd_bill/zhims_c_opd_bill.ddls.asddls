@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for OPD Bill'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.semanticKey: [ 'opd_bill' ]
//@ObjectModel.: [ 'opd_bill' ]
@Search.searchable: true
@UI.badge.title.label: 'OPD Bill'

define root view entity ZHIMS_C_OPD_BILL
  provider contract transactional_query
  as projection on ZHIMS_I_OPD_BILL
{
       @EndUserText.label: 'OPD Bill'
       @Search.fuzzinessThreshold: 0.7
       @Search.defaultSearchElement: true
       @Search.ranking: #HIGH

  key  opd_bill,
       //       @Search.defaultSearchElement: true
       //       @Search.fuzzinessThreshold: 0.7
       //       @Search.ranking: #HIGH
       //      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_PAYER_UHID', element: 'CustomerAccountGroup'},
       //      additionalBinding: [{ localElement: 'payer', element: 'payer' , usage: #RESULT },
       //       { localElement: 'payername', element: 'name' , usage: #FILTER_AND_RESULT }
       //       ]
       //             }]
       @UI.hidden: true
  key  payer,
       //      @ObjectModel.text.element: [ 'payername' ]
       //       @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_PAYER_UHID', element: 'Customer'},
       //      additionalBinding: [{ localElement: 'payer', element: 'payer' , usage: #RESULT },
       //       { localElement: 'payername', element: 'name' , usage: #FILTER_AND_RESULT }
       //       ]
       //             }]
       //       @Search.defaultSearchElement: true
       //       @Search.fuzzinessThreshold: 0.7
       //       @Search.ranking: #HIGH
       //
       //       @EndUserText.label: 'Payer UHID'
       @UI.hidden: true
  key  payeruhid,
       opd_bill_no,
       @EndUserText.label: 'Payer Name'
       //       @ObjectModel.text.element: [ 'payeruhid' ]
       @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_PAYER_UHID', element: 'CustomerName'},useForValidation: true,
             additionalBinding: [{ localElement: 'payer', element: 'CustomerAccountGroup' , usage: #RESULT },
             { localElement: 'payeruhid', element: 'Payerid' , usage: #RESULT }

              ]
                    } ]
       payername,
       @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_pat_info_OPDBILL', element: 'customerid' }, useForValidation: true }]
       @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}

       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       patient_id,
       @EndUserText.label: 'Patient Name'
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       pat_name,
       so,
       @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SCHEME', element: 'text' }, useForValidation: true}]
       @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
       scheme,
       //      @Search.defaultSearchElement: true
       //      @Search.fuzzinessThreshold: 0.7
       //      @Search.ranking: #HIGH
       //      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_TELEBOOKING', element: 'TeleBooking' }}]
       ref,

       vdate,
       zdate,
       ztime,
       @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_TPA_COR', entity.element: 'Customer', useForValidation: true }]
       @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       @UI.hidden: true
       tpa_cor,
       @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAT_SRC', element: 'Zpatsrc' }, useForValidation: true}]
       @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       pat_src,
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_EXT_DOC', entity.element: 'DoctorName', useForValidation: true }]
       @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
       @UI.fieldGroup: [{label: 'External Doctor'}]
       @EndUserText.label: 'External Doctor'

       ext_doctor,
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_HOSPITAL_DOC', entity.element: 'DoctorName', useForValidation: true }]
       @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
       int_doctor,
       @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EITHER', element: 'value_low' }}]
       @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
       either,
       @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_BILL_SETTLE', element: 'value_low' }}]
       @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
       bill_settle,
       @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ADM_STATUS', element: 'value_low' },useForValidation: true,distinctValues: true}]
       @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
       typeofcase,
       rcpt_flag,
       srdiscount,
       @Consumption.valueHelpDefinition: [{ entity:{ name:'I_Currency' , element: 'Currency'}}]
       cuky_field,
       @Semantics.amount.currencyCode: 'cuky_field'
       gross_amount,
       @Semantics.amount.currencyCode: 'cuky_field'
       discount,
       @Semantics.amount.currencyCode: 'cuky_field'
       amount,
       bill_ref,
       @Semantics.amount.currencyCode: 'cuky_field'
       other_amount,
       oref,
       @Semantics.amount.currencyCode: 'cuky_field'
       net_amount,
       @Semantics.amount.currencyCode: 'cuky_field'
       refund_amount,
       refundedby,
       refunddate,
       @Semantics.amount.currencyCode: 'cuky_field'
       cancel_amount,
       @Semantics.amount.currencyCode: 'cuky_field'
       due_amount,
       @Semantics.amount.currencyCode: 'cuky_field'
       rcpt_amount,
       @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
       contentDispositionPreference: #INLINE }
       attachment,
       @Semantics.mimeType: true
       mimetype,
       filename,
       @Semantics.largeObject:{ mimeType: 'pres_mimetype', fileName: 'pres_filename',
       contentDispositionPreference: #INLINE }
       pres_attachment,
       @Semantics.mimeType: true
       pres_mimetype,
       pres_filename,
       @Semantics.largeObject:{ mimeType: 'rcpt_mimetype', fileName: 'rcpt_filename',
       contentDispositionPreference: #INLINE }
       rcpt_attachment,
       @Semantics.mimeType: true
       rcpt_mimetype,
       rcpt_filename,
       @Semantics.user.createdBy: true
       @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_USER', element: 'BusinessPartner'},
       distinctValues: true, useForValidation: true }]
       zcreatedby,
       @Semantics.systemDateTime.createdAt: true
       zcreatedat,
       @Semantics.user.lastChangedBy: true
       @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_USER', element: 'BusinessPartner'},
       distinctValues: true, useForValidation: true }]
       zchngdby,
       @Semantics.systemDateTime.localInstanceLastChangedAt: true
       zlcllastchanged,
       @Semantics.systemDateTime.lastChangedAt: true
       zlastchanged,

       /* Associations */
       _child  : redirected to composition child ZHIMS_C_CLINIC_BOOK,
       _child1 : redirected to composition child ZHIM_C_SERVICES,
       _rcpt   : redirected to composition child ZHIMS_C_OPD_RCPT,
       @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_HIMS_OPD_CALC'
       HideService,
       @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_HIMS_OPD_CALC'
       HideClinic

}
