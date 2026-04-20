@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'value help for OPD e-prescription'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zvh_opd_doc_presc as select from ZHIMS_I_ZOPD_NURSING_STATION
association [1] to ZHIMS_I_ZOPD_DOC_PRESC as _presc on $projection.Opdbill = _presc.Opdbill

{
    key Opdbill,
   
    _presc.Prescno,
    _presc
   
} where _presc.Prescno is null
