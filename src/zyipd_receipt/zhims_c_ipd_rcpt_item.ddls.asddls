@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for IPD Receipt Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_RCPT_ITEM
  as projection on ZHIMS_I_IPD_RCPT_ITEM
{
      @UI.hidden: true
  key Paymenttype,
      //  @UI.hidden: true
  key Receiptid,
      @UI.hidden: true
  key Slno,
      @UI.hidden: true
      Patientid,
      @UI.hidden: true
      Finalpid,
      @UI.hidden: true
      Advpatid,
//      @UI.hidden: true
      Admissionno,
      @UI.hidden: true
      Bedno,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAYMNT_MODE', element: 'text' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Paymentmode,
      @Semantics.amount.currencyCode : 'Cuky'
      Ipdamount,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_MER_BANK', element: 'value_low' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Marchantbank,
      Traceno,
      Approvalcode,
      Ecsno,
      Chequeno,
      Documentsno,
      Ipddate,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_BANKDETAILS', element: 'BankName' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Bank,
      @Consumption.valueHelpDefinition: [{entity: { name: 'I_CURRENCY', element: 'Currency' }}]
      Cuky,
      @UI.hidden: true
      Llastchanged,
      @UI.hidden: true
      Zlastchanged,
      /* Associations */
      _parent : redirected to parent ZHIMS_C_IPD_RCPT_HD
}
