@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View for IPD Surgery header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_IPD_SURG_HDR
  provider contract transactional_query
  as projection on ZHIMS_I_IPD_SURG_HDR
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
  key Admid,
      @ObjectModel.text.element: [ 'Patname' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EMR_PAITENT_ADM', element: 'customerid' },
      additionalBinding: [{ localElement: 'Admid', element: 'AdmissionId' , usage:  #FILTER },
                          { localElement: 'Patname', element: 'concatenated_name', usage: #RESULT }

      ], useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key Patientid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Date'
  key Sydate,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_TYPEOF_IPD', entity.element: 'value_low' },{useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      typeof,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      //      @UI.hidden: true
      Patname,
      @UI.multiLineText: true
      Des,
      Medmovdoc,
      Sytime,
      @UI.hidden: true
      Sursdat,
      @UI.hidden: true
      Surstime,
      @UI.hidden: true
      Suredat,
      @UI.hidden: true
      Suretime,
      CukyField,
      @Semantics.amount.currencyCode : 'CukyField'
      Surgeon,
      @Semantics.amount.currencyCode : 'CukyField'
      Anesthetist,
      @Semantics.amount.currencyCode : 'CukyField'
      Assistant,
      @Semantics.amount.currencyCode : 'CukyField'
      Othspc,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_ORG_UNIT', entity.element: 'text' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      Orgunit,
      Durgpre,
      @Semantics.amount.currencyCode : 'CukyField'
      Drugamt,
      @Semantics.amount.currencyCode : 'CukyField'
      Netamt,
      @Semantics.amount.currencyCode : 'CukyField'
      @UI.hidden: true
      Cancelamt,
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
      _proc : redirected to composition child ZHIMS_C_IPD_SURG_PRO_I,
      _role : redirected to composition child ZHIMS_C_IPD_SURG_ROLE_I,
      _drug : redirected to composition child ZHIMS_C_IPD_SURG_DRUG_I,
      _mate : redirected to composition child ZHIMS_C_IPD_SURG_MATE_I
}
