@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption for Epidural Table'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity ZYEPIDURAL_C_TABLE
  as projection on ZYEPIDURAL_I_TABLE
{
@UI.hidden: true
  key Zuuid,
  @UI.hidden: true
  key AdmId,
  @UI.hidden: true
  key Sid,
      PatientId,
      Ztime,
      Infusion,
      Bolus,
      LevelLr,
      Bp,
      Puls,
      Fhr,
      Comm,
      Zcreatedby,
      Zcreatedat,
      Zchangedby,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _main : redirected to parent ZYEPIDURAL_C_RCD
}
