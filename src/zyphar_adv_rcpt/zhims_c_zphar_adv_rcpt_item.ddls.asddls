@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pharmacy: Advanced Receipt Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZPHAR_ADV_RCPT_ITEM
  as projection on ZHIMS_I_ZPHAR_ADV_RCPT_ITEM
{
  key BillNo,
  key ZpatientId,
  key Advrcptno,
  key ItemNo,

      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_PAYMNT_MODE', entity.element: 'text' }]
//      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      ZpaymntMode,
      @Semantics.amount.currencyCode: 'Cuky'
      Zamt,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_MER_BANK', element: 'value_low' }}]
//      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZmerchantBank,
      TraceNo,
      ApprvlCode,
      EcsNo,
      ChequeDdNo,
      Zdate,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_BANKDETAILS', element: 'Bname' }}]
//      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zbank,
      Cuky,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _adv_rcpt : redirected to parent ZHIMS_C_ZPHAR_ADV_RCPT
}
