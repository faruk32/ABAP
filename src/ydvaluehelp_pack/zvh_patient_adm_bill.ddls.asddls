@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Patient admission & Bill'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define view entity ZVH_PATIENT_ADM_BILL
  as select from ZHIMS_I_PATIENT_REG as _head
  //    left outer join  ZHIMS_I_IPD_ADM       as _admission on _head.customerid = _admission.patient_id
  //    left outer join ZHIMS_I_IPD_DISCHARGE as _discharge on  _head.customerid  = _discharge.Zpatientid
  //                                                        and _admission.adm_id = _discharge.Zadmissionid
  association [*] to ZHIMS_I_IPD_ADM as _admission on  $projection.customerid = _admission.patient_id
                                                   and _admission.adm_id      is not null
  //  association [*] to ZHIMS_I_IPD_DISCHARGE as _discharge on  $projection.customerid  = _discharge.Zpatientid
  //                                                         and _discharge.Zdischargeid is null
{
          @UI.hidden: true
  key     _head.zpatient_id       as zpatient_id,
          @EndUserText.label: 'Admission Id'
  key     _admission.adm_id       as AdmissionId,
          //      @UI.hidden: true
          @EndUserText.label: 'UHID'
          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH
          _head.customerid        as customerid,

          @EndUserText.label: 'Full Name'
          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.7
          @Search.ranking: #HIGH

          _head.concatenated_name as concatenated_name,


          @EndUserText.label: 'Admission Date'

          _admission.adm_date     as AdmissionDate,
          @EndUserText.label: 'Admission Time'
          _admission.adm_time     as AdmissionTime,
          @EndUserText.label: 'Allocated Bed'
          _admission.alloc_bed    as AllocBed,
          @EndUserText.label: 'Adm under Dr 1'
          _admission.adm_under    as AdmUnder1,
          @EndUserText.label: 'Adm under Dr 2'
          _admission.adm_under2   as AdmUnder2,
          @EndUserText.label: 'Adm under Dr 3'
          _admission.adm_under3   as AdmUnder3,


          @UI.hidden: true
          _head.zfname,
          @UI.hidden: true
          _head.zmname,
          @UI.hidden: true
          _head.zlname,
          _head.zmob,
          _admission
          //      _discharge

}
