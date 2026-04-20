@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'value help for bed id'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zvh_bedid
  as select from ZHIMS_I_ZBED_MASTER_DTLD
  //association [*] to ZC_Userlocation as _loc on _loc.user_cb = $session.user
  //  *****************************************************************
  //  location wise fiteration added on 10.10.2025
  //  *****************************************************************
    inner join   ZC_Userlocation as uloc on uloc.user_cb                            = $session.user
                                         and(
                                           (
                                             uloc.Location                          = ZHIMS_I_ZBED_MASTER_DTLD.Location
                                           )
                                           or

                                           (
                                             uloc.Location                          = ''
                                             and(

                                               ZHIMS_I_ZBED_MASTER_DTLD.Location    = 'KOLKATA'
                                               or ZHIMS_I_ZBED_MASTER_DTLD.Location = 'SILIGURI'
                                             )
                                           )
                                         )
  //     **************************************************************
  //association [1] to ZI_PAYER_BED_ITEM AS _ on ZHIMS_I_ZBED_MASTER_DTLD.Bedid = ZI_PAYER_BED_ITEM.Bedid
{
  key ZHIMS_I_ZBED_MASTER_DTLD.Bedid   as Bedid,
  key ZHIMS_I_ZBED_MASTER_DTLD.BedType as Bedtype,
  key ZHIMS_I_ZBED_MASTER_DTLD.Location,
      //    ZI_PAYER_BED_ITEM.Ratetype as Ratetype,
      ZHIMS_I_ZBED_MASTER_DTLD.Floor,
      ZHIMS_I_ZBED_MASTER_DTLD.WardNo,
      ZHIMS_I_ZBED_MASTER_DTLD.WardDesc,
      ZHIMS_I_ZBED_MASTER_DTLD.Availability

}
where
      ZHIMS_I_ZBED_MASTER_DTLD.Availability =  'AVAILABLE'
  and ZHIMS_I_ZBED_MASTER_DTLD.Dummystatus  <> 'YES'
