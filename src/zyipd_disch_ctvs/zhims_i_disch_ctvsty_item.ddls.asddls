@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for IPD CTVS type item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_DISCH_CTVSTY_ITEM
  as select from zipd_dis_ctvsty
  association to parent ZHIMS_I_DISCH_CTVS as _parent on  $projection.Paitentid   = _parent.paitentid
                                                      and $projection.AdmId       = _parent.adm_id
                                                      and $projection.DischargeId = _parent.discharge_id
{
  key paitentid       as Paitentid,
  key adm_id          as AdmId,
  key discharge_id    as DischargeId,
  key item            as Item,
      doctor          as Doctor,
      discipline      as Discipline,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged,
      _parent
}
