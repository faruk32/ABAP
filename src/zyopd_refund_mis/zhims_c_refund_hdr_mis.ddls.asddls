@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for OPD Bill'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_REFUND_HDR_MIS
  provider contract transactional_query
  as projection on ZHIMS_I_REFUND_HDR_MIS
{

  key opd_bill,
  @Search.defaultSearchElement: true
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'payer' },
      additionalBinding: [{ localElement: 'payeruhid', element: 'uhid' , usage: #RESULT }
      ]
      }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      key payer,
     
      payeruhid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_I_PATIENT_REG', element: 'customerid' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE} 
      patient_id,
      so,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SCHEME', element: 'text' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      scheme,
      
      ref,

      vdate,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_TPA_COR', entity.element: 'Customer' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      tpa_cor,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAT_SRC', element: 'Zpatsrc' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      pat_src,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_EXT_DOC', entity.element: 'DoctorName' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @UI.fieldGroup: [{label: 'External Doctor'}]
      @EndUserText.label: 'External Doctor'
      
      ext_doctor,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_HOSPITAL_DOC', entity.element: 'DoctorName' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      int_doctor,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EITHER', element: 'value_low' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      either,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_BILL_SETTLE', element: 'value_low' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      bill_settle,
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
      
      zlcllastchanged,
      zlastchanged,
      /* Associations */
      _CLINICZ : redirected to composition child ZHIMS_C_REFUND_CLINICZ_MIS ,
      _SERVICE : redirected to composition child ZHIMS_C_REFUND_SERVICE_MIS

}
