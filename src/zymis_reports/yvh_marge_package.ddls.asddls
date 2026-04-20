@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Marge Admission Package'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity YVH_MARGE_PACKAGE
  as select from YTF_ADM_PACKAGE
{
  key patientId,
  key admid,
      packname,
      @Semantics.amount.currencyCode : 'cuky'
      packRate,
      cuky

}
