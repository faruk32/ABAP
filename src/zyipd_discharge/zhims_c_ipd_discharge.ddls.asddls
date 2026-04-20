@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for IPD Discharge'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_IPD_DISCHARGE
  provider contract transactional_query
  as projection on ZHIMS_I_IPD_DISCHARGE

{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'AdmissionId', useForValidation: true ,
        additionalBinding: [
        { localElement: 'Zpatientid', element: 'customerid', usage: #FILTER_AND_RESULT },
        { localElement: 'Zpatientname', element: 'concatenated_name', usage: #RESULT }]
        }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key Zadmissionid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'customerid', useForValidation: true,
           additionalBinding: [
           { localElement: 'Zadmissionid', element: 'AdmissionId', usage: #FILTER },
           { localElement: 'Zpatientname', element: 'concatenated_name', usage: #RESULT }
           ]
            } ]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'UHID'
      @ObjectModel.text.element: [ 'Zpatientname' ]
  key Zpatientid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key Zdischargeid,
      //      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'concatenated_name', useForValidation: true}]
      //       @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      //      @UI.hidden: true
      Zpatientname,
      @UI.hidden: true
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_GENDER', element: 'value_low'},
      distinctValues: true }]
      Admdt,
      @UI.hidden: true
      Zgender,
      //      @UI.multiLineText: true
      //      @Semantics.
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_DISCHARGETYPE', element: 'text'}, useForValidation: true }]
      @EndUserText.label: 'Discharge Type'
      Zdischargedesc,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      Zdate,
      Ztime,
      Zeffectdt,
      Zeffecttime,
      @Semantics.user.createdBy: true
      Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
      @Semantics.user.lastChangedBy: true
      Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged
}
