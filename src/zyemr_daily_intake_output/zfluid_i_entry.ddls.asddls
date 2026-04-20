@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface view for Patient intake output'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zfluid_i_entry
  as select from zfluid_entry as base
  association to parent zfluid_i_patient as _patientinfo on  $projection.patientid = _patientinfo.PatientID
                                                         and $projection.entrydate = _patientinfo.EntryDate

{
  key base.patientid,
  key base.entrydate,
  key base.zuuid,   
      base.time,
      base.oral_rt,
      base.blood,
      base.tpn,
      base.medicine,
      base.medicine_amt,
      base.iv_fluid,
      base.iv_fluid_amt,
      base.intake_total,
      base.urine,
      base.rt_asp,
      base.stool,
      base.vomit,
      base.drain1,
      base.drain2,
      base.output_total,
      zcreatedby,
      zcreatedat,
      zchangedby,
      zlcllastchanged,
      zlastchanged,
      _patientinfo
}
