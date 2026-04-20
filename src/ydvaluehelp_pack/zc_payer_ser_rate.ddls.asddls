@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View for payer wise service rate'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZC_PAYER_SER_RATE provider contract transactional_query
  as projection on ZI_PAYER_SER_RATE
{
@Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SER_MAT', element: 'Material' },
      additionalBinding: [
      {localElement: 'Matdesc', element: 'MaterialDescription', usage: #RESULT},
      {localElement: 'Matgrp', element: 'ProductGroup', usage: #RESULT}
//      {localElement: 'charge' , element: 'rate', usage: #RESULT }
      ], 
      useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    key Matcode,
    Matdesc,
    Matgrp,
    Form,
    @Semantics.amount.currencyCode: 'cuky'
    Zcghs,
    @Semantics.amount.currencyCode: 'cuky'
    Zwbsh,
    @Semantics.amount.currencyCode: 'cuky'
    Zadbirla,
    @Semantics.amount.currencyCode: 'cuky'
    Zhdfc,
    @Semantics.amount.currencyCode: 'cuky'
    Zstheins,
    @Semantics.amount.currencyCode: 'cuky'
    Zself,
    Cuky
}
