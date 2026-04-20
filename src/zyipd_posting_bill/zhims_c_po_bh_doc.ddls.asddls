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
define view entity ZHIMS_C_PO_BH_DOC
  as projection on ZHIMS_I_PO_BH_DOC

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
      Payercat,
      Payeruhid,
      Payername,
      Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      Rate,

      _FBILL_HDR : redirected to parent ZHIMS_C_IPD_POSTINGBILL_HDR
}
