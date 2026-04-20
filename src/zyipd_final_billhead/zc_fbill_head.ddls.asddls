@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view IPD Final bill head'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZC_FBILL_HEAD
  provider contract transactional_query
  as projection on ZI_FBILL_HEAD
{

      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_FBILL_SER_MAT', entity.element: 'ProductGroup'}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'Material Group'
  key Mtart,
  //      @Consumption.valueHelpDefinition: [{label: 'Bill Head', entity: { name: 'ZI_ZBILL_HEAD_TY', element: 'Billhead' },
//      //      distinctValues: true, useForValidation: true,
//      additionalBinding: [{ localElement: 'Subbillhead', element: 'Billsubhead', usage: #FILTER }]
//        }]
//      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key    Billhead,
      @UI.hidden: true
//      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_FBILL_SER_MAT', entity.element: 'Material',
//        additionalBinding: [
//                            {localElement: 'Matdesc', element: 'MaterialDescription', usage: #RESULT},
//                            {localElement: 'Mtart', element: 'ProductType', usage: #RESULT}
//      ]}]
//      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      Matnr,
      @UI.hidden: true
//      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_FBILL_SER_MAT', entity.element: 'MaterialDescription'}]
//      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      Matdesc,
//      @Consumption.valueHelpDefinition: [{label: 'Bill Subhead', entity: { name: 'ZI_ZBILL_HEAD_TY', element: 'Billsubhead' },
//      //      distinctValues: true, useForValidation: true,
//      additionalBinding: [{ localElement: 'BillHead', element: 'Billhead', usage: #FILTER_AND_RESULT }]
//        }]
//      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      //      @UI.textArrangement: #TEXT_ONLY
      Subbillhead,
      Name,
      _child : redirected to composition child ZC_BILLHEAD_DISCOUNT
}
