@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BillHead BED C View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_PAT_BH_PHARMA
  as projection on zhims_i_pat_bh_pharma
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
      Rate ,
      @Semantics.amount.currencyCode: 'Cukyfield'
      Amount ,
      Consumflag,

      _FBILL_HDR : redirected to parent ZHIMS_C_ZIPD_FBILL_HDR
} //where Amount > 0
