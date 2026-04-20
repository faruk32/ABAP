@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View: Pharmacy Hide Refund Item'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZPHAR_HIDERFND_I
  as projection on ZHIMS_I_zphar_hiderfnd_i
{
  key ZhideRefundNo,
  key ZitemNo,
//      @Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_I_PATIENT_REG', element: 'customerid' }}]
//     @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key ZpatientId,
      Refund,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _zphar_hiderfnd : redirected to parent ZHIMS_C_zphar_hiderfnd
}
