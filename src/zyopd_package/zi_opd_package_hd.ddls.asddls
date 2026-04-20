@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'basic view for OPD PACKAGE'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_OPD_PACKAGE_HD
  as select from zopd_pack_hd    as header
  //  *****************************************************************
  //  location wise fiteration added on 22.09.2025
  //  *****************************************************************
    inner join   ZC_Userlocation as uloc on uloc.user_cb          = $session.user
                                         and(
                                           (
                                             uloc.Location        = header.location
                                           )
                                           or

                                           (
                                             uloc.Location        = ''
                                             and(
                                               header.location    = ''
                                               or header.location = 'KOLKATA'
                                               or header.location = 'SILIGURI'
                                             )
                                           )

                                           or

                                           (
                                             uloc.Location        = 'KOLKATA'
                                             and(
                                               header.location    = ''
                                               or header.location = 'KOLKATA'
                                             )
                                           )

                                         )
  //     **************************************************************
  composition [*] of ZI_OPD_PACKAGE_IT as _item
{
  key header.material,
  key header.location,
      header.materialdes,
      header.department,
   
      header.docfee_appl,
      @Semantics.user.createdBy: true
      header.zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      header.zcreatedat,
      @Semantics.user.lastChangedBy: true
      header.zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      header.zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      header.zlastchanged,
      _item
}
