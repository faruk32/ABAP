@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View For PostBill Surgery'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_PROBILL_SURG_DTLS
  as projection on ZHIMS_I_IPD_PROBILL_SURG_DTLS
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EMR_PAITENT_ADM', element: 'AdmissionId' },
        additionalBinding: [
        { localElement: 'Patientid', element: 'customerid', usage:  #FILTER_AND_RESULT },
        { localElement: 'Patname', element: 'concatenated_name', usage: #RESULT }

        ], useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key admid,
      @ObjectModel.text.element: [ 'Patname' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EMR_PAITENT_ADM', element: 'customerid' },
      additionalBinding: [{ localElement: 'Admid', element: 'AdmissionId' , usage:  #FILTER },
                          { localElement: 'Patname', element: 'concatenated_name', usage: #RESULT }

      ], useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key patientid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Date'
  key sydate,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_TYPEOF_IPD', entity.element: 'value_low' },{useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      typeof,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      //      @UI.hidden: true
      patname,
      @UI.multiLineText: true
      des,
      medmovdoc,
      sytime,
      @UI.hidden: true
      sursdat,
      @UI.hidden: true
      surstime,
      @UI.hidden: true
      suredat,
      @UI.hidden: true
      suretime,
      cuky_field,
      @Semantics.amount.currencyCode : 'Cuky_Field'
      surgeon,
      @Semantics.amount.currencyCode : 'Cuky_Field'
      anesthetist,
      @Semantics.amount.currencyCode : 'Cuky_Field'
      assistant,
      @Semantics.amount.currencyCode : 'Cuky_Field'
      othspc,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_ORG_UNIT', entity.element: 'text' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      orgunit,
      durgpre,
      @Semantics.amount.currencyCode: 'cuky_field'
      drugamt,
      @Semantics.amount.currencyCode: 'cuky_field'
      netamt,
      @Semantics.amount.currencyCode: 'cuky_field'
      cancelamt,
      zcreatedby,
      zcreatedat,
      zchngdby,
      zlcllastchanged,
      zlastchanged,
      _SURGDR : redirected to composition child ZHIMS_C_IPD_POSTBILL_SURG_DRUG,
      _SURGMA : redirected to composition child ZHIMS_C_IPD_POSTBILL_SURG_MATE,
      _SURGRO : redirected to composition child ZHIMS_C_IPD_POSTBILL_SURG_ROLE,
      _SURGPR : redirected to composition child ZHIMS_C_IPD_POSTBILL_SURG_PRO,
      _ROOT   : redirected to parent ZHIMS_C_IPD_POBILL_HD_SURGERY
}
