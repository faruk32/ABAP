@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pharmacy Receipt Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZPHAR_RCPT_ITM
  as projection on ZHIMS_I_zphar_rcpt_itm
{

  key BillNo,
  key ZpatientId,
  key Rcptno,
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key ItemNo,

      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAYMNT_MODE', element: 'text' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZpaymntMode,
      @Semantics.amount.currencyCode: 'cuky'
      Zamt,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_MER_BANK', element: 'value_low' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZmerchantBank,
      TraceNo,
      ApprvlCode,
      EcsNo,
      ChequeDdNo,
      ZdocNo,
      Zdate,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_BANKDETAILS', element: 'Bname' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zbank,
      Cuky,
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
      _phar_rcpt : redirected to parent ZHIMS_C_ZPHAR_RCPT

}
