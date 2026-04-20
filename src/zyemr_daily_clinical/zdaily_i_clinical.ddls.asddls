@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View for Daily Clinical Chart'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZDAILY_I_CLINICAL
  as select from zdaily_clinical
  association to parent ZPATIENT_I_INFO as _PatientInfo on  $projection.PatientID = _PatientInfo.PatientID
                                                        and $projection.EntryDate = _PatientInfo.EntryDate
{
  key patient_id      as PatientID,
  key entry_date      as EntryDate,
  key zuuid           as UUID,
      time            as Time,
      pulse_min       as PulseMin,
      bp              as Bp,
      resp_min        as RespMin,
      spo2            as SPO2,
      flow_lt         as FlowLt,
      temp_fahrenheit as TempInFahrenheit,
      @Semantics.user.createdBy: true
      zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchangedby      as Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged,

      _PatientInfo
}
