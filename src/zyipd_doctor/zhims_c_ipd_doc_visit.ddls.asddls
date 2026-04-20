@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for IPD Doctor Visitor'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_IPD_DOC_VISIT
  provider contract transactional_query
  as projection on ZHIMS_I_IPD_DOC_VISIT
{
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EMR_PAITENT_ADM', element: 'AdmissionId' },
      additionalBinding: [
      { localElement: 'patient_id', element: 'customerid', usage:  #FILTER_AND_RESULT },
      { localElement: 'fullname', element: 'concatenated_name', usage: #RESULT }
      ], useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key adm_id,
      @ObjectModel.text.element: [ 'fullname' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EMR_PAITENT_ADM', element: 'customerid' },
      additionalBinding: [{ localElement: 'adm_id', element: 'AdmissionId' , usage:  #FILTER },
                          { localElement: 'fullname', element: 'concatenated_name', usage: #RESULT }
      ], useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}

  key patient_id,
      @UI.hidden: true
      @EndUserText.label: 'Date'
  key vdate,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH  
      @EndUserText.label: 'System Date'  
      sydate,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Patient Name'
      fullname,
      payer,
      payeruhid,
      cuky_field,
      @Semantics.amount.currencyCode: 'cuky_field'
      netamount,
      @Semantics.amount.currencyCode: 'cuky_field'
      cancelamt,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_IPD_PRE', element: 'text'},
      distinctValues: true}]
      @UI.hidden: true
      prepd,
      @Semantics.user.createdBy: true
      Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
      @Semantics.user.lastChangedBy: true
      Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged,
      /* Associations */
      _item : redirected to composition child ZHIMS_C_IPD_DOC_VISIT_ITM
}
