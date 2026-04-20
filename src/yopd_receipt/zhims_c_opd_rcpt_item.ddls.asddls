@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for OPD Receipt Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true

define view entity ZHIMS_C_OPD_RCPT_ITEM
  as projection on ZHIMS_I_OPD_RCPT_ITEM
{
  key Receiptno,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_C_PATIENT_REG', element: 'customerid' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key patientid,
  key Billno,
  key Slno,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAYMNT_MODE', element: 'text' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Paymentmode,
      @Semantics.amount.currencyCode: 'cuky'
      Opdamount,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_MER_BANK', element: 'value_low' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Marchantbank,
      Traceno,
      Approvalcode,
      Ecsno,
      Chequeno,
      Documentsno,
      Opddate,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_BANKDETAILS', element: 'Bname' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Bank,
      Cuky,
      @Semantics.systemDateTime.lastChangedAt: true
      Llastchanged,
      @Semantics.systemDateTime.createdAt: true
      Zlastchanged,
      _parent : redirected to parent ZHIMS_C_OPD_RCPT_HD
}
