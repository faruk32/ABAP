@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'projection view for OPD RCPT'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_OPD_RCPT
  as projection on ZHIMS_I_OPD_RCPT
{
  key opd_bill,
  key slno,
  key payer,
  key payeruhid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAYMNT_MODE', element: 'text' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      paymentmode,
      @Semantics.amount.currencyCode: 'cuky'
      opdamount,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_MER_BANK', element: 'value_low' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      marchantbank,
      traceno,
      approvalcode,
      ecsno,
      chequeno,
      documentsno,
      opddate,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_BANKDETAILS', element: 'BankName' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      bank,

      cuky,
      zcreatedby,
      zcreatedat,
      zchngdby,
      @Semantics.user.localInstanceLastChangedBy: true
      zllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      /* Associations */
      _parent : redirected to parent ZHIMS_C_OPD_BILL
}
