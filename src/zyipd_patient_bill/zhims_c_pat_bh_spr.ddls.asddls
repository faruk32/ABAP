@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BillHead SPR Composite'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_PAT_BH_SPR
  as projection on ZHIMS_I_PAT_BH_SPR
{
  key Patientid,
  key Ipdbill,
  key Itmno,
  key Currentdate,
      @ObjectModel.text.element: [ 'Matdesc' ]
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAYER_RATE_ITEM', element: 'matnr' },
      additionalBinding: [{ localElement: 'Matdesc', element: 'matdesc' , usage: #FILTER_AND_RESULT }]
      }]
  key Matnr,
  key Subbillhead,
      Billhead,
      Admid,
      Admissiondate,
      @EndUserText.label: 'Service'
      Matdesc,
      Discount,
      Cancelrsn,
      Matgrp,
      Matalias,
      Payercat,
      Payeruhid,
      Payername,
      Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      Rate,
      /* Associations */

      _FBILL_HDR : redirected to parent ZHIMS_C_ZIPD_FBILL_HDR
}
//where
//  Rate > 0
