@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZOPD_CS Header view'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_OPD_CS
  as select from zopd_cs
  composition [*] of ZHIMS_I_OPD_CS_ITM as _child
   

{
  key zdoctorid   as Zdoctorid,
      zdoctorname as Zdoctorname,
      zclinictype as Zclinictype,
      zvalidfrom  as Zvalidfrom,
      zvalidto    as Zvalidto,
      zlcllastchanged,
      zlastchanged,
// Expose
      _child
//
}
