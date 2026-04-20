@EndUserText.label: 'BillHead Pharmacy Refund C View'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define view entity ZHIMS_C_PAT_BH_PHARRFND
  as projection on ZHIMS_I_PAT_BH_PHARRFND
{
  key Patientid,
  key Ipdbill,
  key Itmno,
  key Currentdate,
      @Consumption.valueHelpDefinition: [{entity: { name: 'YVH_SURG_DRUG', element: 'Material' },
      additionalBinding: [{ localElement: 'Matdesc', element: 'Description' , usage: #FILTER_AND_RESULT }]
      }]
  key Matnr,
      Admid,
      Admissiondate,
      Matdesc,
      Matgrp,
      Billhead,
      Subbillhead,
      Payercat,
      Payeruhid,
      Payername,
      Cukyfield,
      Quan,
      @Semantics.quantity.unitOfMeasure : 'Quan'
      Zqty,
      @Semantics.amount.currencyCode: 'Cukyfield'
      Rate,
      @Semantics.amount.currencyCode: 'Cukyfield'
      Amount,
      @EndUserText.label: 'Consumable'
      Consumflag,
      _FBILL_HDR : redirected to parent ZHIMS_C_ZIPD_FBILL_HDR
} //where Amount > 0
