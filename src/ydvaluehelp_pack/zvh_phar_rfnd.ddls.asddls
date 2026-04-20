@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for pharmacy Refund'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_PHAR_RFND as select from ZHIMS_I_PHAR_BILL
{
    key ZpatientId,
    key ZpharBillNo,
    @UI.hidden: true
    key AdmId

}
