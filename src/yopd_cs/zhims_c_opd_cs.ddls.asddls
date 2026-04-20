@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZOPD_CS Consumption View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_OPD_CS
  provider contract transactional_query
  as projection on ZHIMS_I_OPD_CS
{

  key Zdoctorid,
      @ObjectModel.text.element: [ 'Zdoctorid' ]
      Zdoctorname,
      Zclinictype,
      Zvalidfrom,
      Zvalidto,
      zlcllastchanged,
      zlastchanged,
      /* Associations */
      _child : redirected to composition child ZHIMS_C_OPD_CS_ITM
}
