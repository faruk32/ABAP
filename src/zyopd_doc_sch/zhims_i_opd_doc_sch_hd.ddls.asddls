@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Doctor Scheduling header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_OPD_DOC_SCH_HD
  as select from zopd_doc_sche   as header
  //  *****************************************************************
  //  location wise fiteration added on 18.09.2025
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
  composition [*] of ZHIMS_I_OPD_DOC_SCH_ITEM as _child
  composition [*] of zhims_i_opd_doc_leave    as _leave
{
  key header.dept            as Dept,
  key header.docname         as Docname,
  key header.location        as Location,
      header.docid           as Docid,
      @Semantics.user.createdBy: true
      header.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      header.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      header.zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      header.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      header.zlastchanged    as Zlastchanged,
      _child,
      _leave
}
