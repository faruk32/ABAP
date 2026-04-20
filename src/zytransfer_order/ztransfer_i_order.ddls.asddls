@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View for transfer Order'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZTRANSFER_I_ORDER
  as select from ztransfer_order
{
  key zuuid             as Zuuid,
  key patient_code      as PatientCode,
      patient_name      as PatientName,
      age               as Age,
      sex               as Sex,
      from_dr           as FromDr,
      from_bed          as FromBed,
      to_dr             as ToDr,
      to_bed            as ToBed,
      prov_diagnosis    as ProvDiagnosis,
      current_status    as CurrentStatus,
      shifting_reason   as ShiftingReason,
      further_pan       as FurtherPan,
      medication        as Medication,
      from_signature    as FromSignature,
      from_timestamp    as FromTimestamp,
      from_registration as FromRegistration,
      to_signature      as ToSignature,
      zdate             as zdate,
      ztime             as ztime,
      to_registration   as ToRegistration,
      attachment        as Attachment,
      mimetype          as Mimetype,
      filename          as Filename,
      zcreatedby        as Zcreatedby,
      zcreatedat        as Zcreatedat,
      zchangedby        as Zchangedby,
      zlcllastchanged   as Zlcllastchanged,
      zlastchanged      as Zlastchanged
}
