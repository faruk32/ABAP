@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for ZHIMS_I_PHAR_BILL'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_C_PHAR_BILL_PRJ
  provider contract transactional_query
  as projection on ZHIMS_I_PHAR_BILL
{
      //      @Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_I_PATIENT_REG', element: 'zpatient_id' }}]
      //      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key ZpatientId,
  key ZpharBillNo,
  key AdmId,
  key Stlocation,
      Zdate,
      ZeffDate,
      ZeffTime, 
      ZprvBillDesc,
      ZcustStatus, 
      ZipdPatientId,
      ZopdPatientId,
      ZregPatientId,
      ZextCust,
      ZrefDr,
      ZhospDr,
      ZbillSetlmnt,
      ZbasedOn,
      ZmanualBillNo,
      CukyField,
      @Semantics.amount.currencyCode: 'CukyField'
      ZgrossAmt,
      @Semantics.amount.currencyCode: 'CukyField'
      ZdiscAmt,
      @Semantics.amount.currencyCode: 'CukyField'
      ZnetAmt,
      img_url,
      ZcreatedBy,
      ZcreatedAt,
      ZchangedBy,
      Zlcllastchanged,
      Zlastchanged
      /* Associations */
      //      _drug_itm,
      //      _pkg_itm
}
