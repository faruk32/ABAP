@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view of Bill head hierarchy hd'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true

define root view entity ZC_BILLHEAD_HIERARCHY_HD
  provider contract transactional_query
  as projection on ZI_BILLHEAD_HIERARCHY_HD
{
       @Consumption.valueHelpDefinition: [{ entity.name: 'ZSer_Mat_IPD_Surg', entity.element: 'Material',
       additionalBinding: [{ localElement: 'Matdes', element: 'MaterialDescription', usage: #FILTER_AND_RESULT }],
       useForValidation: true
       } ]
       @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
       @EndUserText.label: 'Material Code'
  key  Matcode,
       @Consumption.valueHelpDefinition: [{ entity:{
           name: 'ZVH_PLANT', element: 'value_low'},
           distinctValues: true,
           useForValidation: true
           }]
       @EndUserText.label: 'Plant'
  key  Plant,
       @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_ALLOTEDBED', element: 'cbed_type'} }]
       @EndUserText.label: 'Bed Type'
  key  Bedty,
       @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'payer' },
       additionalBinding: [{ localElement: 'Payeruhid', element: 'uhid', usage: #FILTER },
       {localElement: 'Payername', element: 'name', usage: #FILTER}] }]
       @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
       @EndUserText.label: 'Payer Category'
  key  Payercat,
       @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'uhid' },
       additionalBinding: [{ localElement: 'Payercat', element: 'payer', usage: #FILTER_AND_RESULT },
       {localElement: 'Payername', element: 'name'}]}]
       @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
       @EndUserText.label: 'Payer uhid'
  key  Payeruhid,
       @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'name' },
       additionalBinding: [{ localElement: 'Payeruhid', element: 'uhid', usage: #FILTER_AND_RESULT }]
       //       useForValidation: true
        }]
       @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
       @EndUserText.label: 'Payer Name'
       Payername,
       @EndUserText.label: 'Material Description'
       Matdes,
       @EndUserText.label: 'Material Detail Description'
       matdes_dtl,
       Serid,

       @UI.hidden: true
       CukyField,
       @Semantics.amount.currencyCode :'CukyField'
       Netprice,
       @EndUserText.label: 'Days Stay'
       Nodaysstay,
       @EndUserText.label: 'Valid From'
       Vfrom,
       @EndUserText.label: 'valid To'
       Vto,
       @EndUserText.label: 'Department'
       Department,
       Zlcllastchanged,
       Zlastchanged

}
