@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help post billing item value help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_IPD_POSTING_BILL_ITEM
  as select from ZTF_IPD_POSTING_BILL_VH
{
  key  admid,
  key  patientid,
  key  subbillno,
  key  subbillitemno,
       subbilltype,
       mat_des,
       matnr,
       zdate
}
