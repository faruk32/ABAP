@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Payer Uhid'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_PAYER_UHID
  //  as select from I_Customer // Siliguri rollout change on 10.10.2025
  as select from ZEXT_I_Customer as i_cust
  //  //  *************************************************

  //    left outer join ZI_OPD_PACKAGE_HD   as srv_pack on srv_pack.material = c_bom.Material

    inner join   ZC_Userlocation as uloc on uloc.user_cb          = $session.user
                                         and(
                                           (
                                             uloc.Location        = i_cust.Location
                                             or(
                                               i_cust.Location    = ''
                                             )
                                             //                                                        and uloc.Location       = srv_pack.location
                                           )
                                           or(
                                             uloc.Location        = ''
                                             and(
                                               i_cust.Location    = 'KOLKATA'
                                               or i_cust.Location = 'SILIGURI'
                                               or i_cust.Location = ''
                                             )
                                           )
                                         )
  // *******************************************************************F
{
       @EndUserText.label: 'UHID'
  key  i_cust.Customer as Payerid,
  key  i_cust.Location, // Siliguri rollout change on 10.10.2025
       @EndUserText.label: 'Payer'
       i_cust.CustomerName,
       @EndUserText.label: 'Payer Category'
       i_cust.CustomerAccountGroup,
       @UI.hidden: true
       i_cust.TaxNumber3,

       i_cust.DeletionIndicator

}

where
  (
       i_cust.CustomerAccountGroup = 'ZCGH'
    or i_cust.CustomerAccountGroup = 'ZCOR'
    or i_cust.CustomerAccountGroup = 'ZINS'
    or i_cust.CustomerAccountGroup = 'ZTPA'
    or i_cust.CustomerAccountGroup = 'ZTPC'
    or i_cust.CustomerAccountGroup = 'ZWBH'
    or i_cust.CustomerAccountGroup = 'ZSCC'
    or i_cust.CustomerAccountGroup = 'ZIND'
    or i_cust.CustomerAccountGroup = 'ZPPN'
    or i_cust.CustomerAccountGroup = 'ZSER'
  )
  and  i_cust.DeletionIndicator    is initial
