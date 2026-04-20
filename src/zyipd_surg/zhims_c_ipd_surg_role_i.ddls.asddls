@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View for IPD Surgery Role Play item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_SURG_ROLE_I
  as projection on ZHIMS_I_IPD_SURG_ROLE_I
{
  key Admid,
      @UI.hidden: true
  key Patientid,
  key Itemno,
//      @UI.hidden: true
  key Sydate,
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      Hosdoc,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_ROLE_PLAY', entity.element: 'text' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      Rolepl,
      @Consumption.valueHelpDefinition: [{entity: { name: 'I_CURRENCY', element: 'Currency'}, useForValidation: true }]
      CukyField,
      @Semantics.amount.currencyCode :'CukyField'
      Fees,
      Cancelrsn,
      Remarks,
      Cancel,
      Candt,
      Cancelby,
      Zcreatedby,
      Zcreatedat,
      Zchngdby,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _parent : redirected to parent ZHIMS_C_IPD_SURG_HDR
}
