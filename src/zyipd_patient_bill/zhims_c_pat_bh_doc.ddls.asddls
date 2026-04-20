@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BillHead Doctor C View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_PAT_BH_DOC
  as projection on ZHIMS_I_PAT_BH_DOC

{
  key Patientid,
  key Ipdbill,
  key Itmno,
  key Currentdate,

      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DOCTORS', element: 'DoctorId' },
      additionalBinding: [{ localElement: 'Matdesc', element: 'DoctorName' , usage: #FILTER_AND_RESULT }]
      }]
  key Matnr,
      Admid,
      Admissiondate,
      Matdesc,
      Matgrp,
      Billhead,
      Subbillhead,
      Discount,
      Cancelrsn,
      Payercat,
      Payeruhid,
      Payername,
      Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      Rate,

      _FBILL_HDR : redirected to parent ZHIMS_C_ZIPD_FBILL_HDR
}
//where
//  Rate > 0
