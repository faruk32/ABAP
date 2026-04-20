@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZOPD_CS Item view'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
//@Metadata.allowExtensions: true
define view entity ZHIMS_I_OPD_CS_ITM
  as select from zopd_cs_item
  association to parent ZHIMS_I_OPD_CS as _parent on $projection.Zdoctorid = _parent.Zdoctorid
//                                                    and $projection.Zslno = _parent.Zslno
{
  key zdoctorid        as Zdoctorid,
  key zslno            as Zslno,
      zday             as Zday,
      ztimefromhour    as Ztimefromhour,
      ztimefrommin     as Ztimefrommin,
      ztimetohour      as Ztimetohour,
      ztimetomin       as Ztimetomin,
      zscheduleweek    as Zscheduleweek,
      zmaxallowbooking as Zmaxallowbooking,
      zopd_cs_item.zlastchanged,
      zopd_cs_item.zlcllastchanged,
      _parent
}
