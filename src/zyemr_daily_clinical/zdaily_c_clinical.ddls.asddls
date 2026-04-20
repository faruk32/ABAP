@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View Daily Clinical Chart'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZDAILY_C_CLINICAL
  as projection on ZDAILY_I_CLINICAL
{
  key PatientID,
  key EntryDate,
  key UUID, 
      Time,
      @EndUserText.label: 'Pulse/Min'
      PulseMin,
      @EndUserText.label: 'B.P.'
      Bp,
      @EndUserText.label: 'Resp/Min'
      RespMin,
      @EndUserText.label: 'SPO2'
      SPO2,
      @EndUserText.label: 'Flow/Lt'
      FlowLt,
      @EndUserText.label: 'Temp(°F)'
      TempInFahrenheit,
      Zcreatedby,
      Zcreatedat,
      Zchangedby,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _PatientInfo : redirected to parent ZPATIENT_C_INFO
}
