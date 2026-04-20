@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material for OT Surgery'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZVH_STORAGE_LOCATION_SURGERY
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(p_domain_name : 'ZST_LOCATION_DRUG') as stloc
    inner join   ZC_Userlocation                                                    as uloc on uloc.user_cb     = $session.user
                                                                                            and(
                                                                                              (
                                                                                                uloc.Location    = stloc.text
                                                                                              )
                                                                                              or

                                                                                              (
                                                                                                uloc.Location    = ''
                                                                                                and(

                                                                                                  stloc.text    = 'KOLKATA'
                                                                                                  or stloc.text = 'SILIGURI'
                                                                                                )
                                                                                              )
                                                                                            )
{
      @UI.hidden: true
  key stloc.domain_name,
      @UI.hidden: true
  key stloc.value_position,
      @UI.hidden: true
  key stloc.language,
      stloc.value_low,
      @UI.hidden: true
      stloc.text
}
