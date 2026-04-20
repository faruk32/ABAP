@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Check Patient Status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity YCHECK_PATIENT_STATUS
  as select from zipd_fbill_hdr
  //  association [*] to zipd_fbill_hdr as _fbill on $projection.adm_id = _fbill.adm_id
  association [1] to zipd_disward as _disward on  $projection.adm_id     = _disward.admissionid
                                              and $projection.patient_id = _disward.patientid

{
  key patient_id,
  key adm_id,
  key ipd_bill,
  key _disward.diswardid,
  key _disward.dischargeid,
      status,
      case
      when _disward.diswardid is not initial then 'Discharge Ward'
      when status = 'FINAL' then 'Final'
      when status = 'DISCHARGE' then 'Discharge'
      else 'Provisional'
      end as fbillstatus,

      _disward

}
