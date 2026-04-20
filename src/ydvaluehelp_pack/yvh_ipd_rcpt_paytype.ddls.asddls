@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH for IPD rcpt payment type'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity YVH_IPD_RCPT_PAYTYPE as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(
                                                         p_domain_name:'ZPAY_MODE')
{
    @UI.hidden: true
    key domain_name,
    @UI.hidden: true
    key value_position,
    @UI.hidden: true
    key language,
    @UI.hidden: true
    value_low,
    text
}
