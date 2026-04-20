@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption for Vap Bundle Order'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity ZYVAP_C_ORDER
  as projection on ZYVAP_I_ORDER
{
@UI.hidden: true
  key Zuuid,
  @UI.hidden: true
  key PatientCode,
  @UI.hidden: true
  key Sid,
      BundleDate,
      MDay,
      MHead,
      MVacation,
      MPud,
      MDvt,
      MDaily,
      MAsp,
      MRegular,
      MSig,
      EDay,
      EHead,
      EVacation,
      EPud,
      EDvt,
      EDaily,
      EAsp,
      ERegular,
      ESig,
      NDay,
      NHead,
      NVacation,
      NPud,
      NDvt,
      NDaily,
      NAsp,
      NRegular,
      NSig,
      Zcreatedby,
      Zcreatedat,
      Zchangedby,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _bundle : redirected to parent ZYVAP_C_BUNDLE
}
