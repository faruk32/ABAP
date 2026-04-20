@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for OPD Receipt Header'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_OPD_RCPT_HD
  provider contract transactional_query
  as projection on ZHIMS_I_OPD_RCPT_HD
{
  key Receiptno,                                                                                 
  key patientid,
  @Search.defaultSearchElement: true
   @Search.fuzzinessThreshold: 0.7                                                                         
   @Search.ranking: #HIGH
   @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },
   additionalBinding: [{ localElement: 'patientid', element: 'PATIENTID' , usage: #RESULT },
                       { localElement: 'Billamount', element: 'NETAMOUNT' , usage: #RESULT },
                       { localElement: 'Cuky', element: 'CUKY' , usage: #RESULT }]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key Billno,
      Paydate,
      Paytime,
      @Semantics.amount.currencyCode: 'cuky'
      Billamount,
      @Semantics.amount.currencyCode: 'cuky'
      Dueamount,
      @Semantics.amount.currencyCode: 'cuky'
      Receamount,
      Cuky,
      @UI.multiLineText: true
      Reason,
      @Semantics.systemDateTime.lastChangedAt: true
      Llastchanged,
      @Semantics.systemDateTime.createdAt: true
      Zlastchanged,
      _child : redirected to composition child ZHIMS_C_OPD_RCPT_ITEM
      //    _association_name // Make association public

}
