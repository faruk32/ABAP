@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Definition View of Dialysis Orders'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZYDIALYSIS_I_ORDERS
  as select from zydialysis_order as orders
  association to parent ZYDIALYSIS_I_NOTES as _Notes on  $projection.Zuuid = _Notes.Zuuid
                                                     and $projection.AdmId = _Notes.AdmId
{
  key orders.zuuid      as Zuuid,
  key orders.adm_id     as AdmId,
  key orders.sid        as sid,
      orders.entry_time as EntryTime,
      orders.bp         as Bp,
      orders.pulse      as Pulse,
      orders.blood      as Blood,
      orders.vp         as Vp,
      orders.tmp        as Tmp,
      orders.uf         as Uf,
      orders.remark     as Remark,
      zcreatedby        as Zcreatedby,
      zcreatedat        as Zcreatedat,
      zchangedby        as Zchangedby,
      zlcllastchanged   as Zlcllastchanged,
      zlastchanged      as Zlastchanged,
      _Notes
}
