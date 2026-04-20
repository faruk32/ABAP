@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'basic view of I_BusinessPartner'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_BusinessPartner as select from I_BusinessPartner
{
    key BusinessPartner,
    BusinessPartnerCategory,

    BusinessPartnerGrouping,
    BusinessPartnerFullName
 
} where BusinessPartnerGrouping = 'ZTPA' //and BusinessPartnerGrouping = 'ZCGH'
