@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption for Dialysis Orders'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity ZYDIALYSIS_C_ORDERS
  as projection on ZYDIALYSIS_I_ORDERS
{
  @UI.hidden: true
  key Zuuid,
  @UI.hidden: true
  key AdmId,
  @UI.hidden: true
  key sid,  
      EntryTime,
      Bp,
      Pulse,
      Blood,
      Vp,
      Tmp,
      Uf,
      Remark,
      Zcreatedby,
      Zcreatedat,
      Zchangedby,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _Notes : redirected to parent ZYDIALYSIS_C_NOTES
}
