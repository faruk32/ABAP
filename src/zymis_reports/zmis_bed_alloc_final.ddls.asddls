@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Final view of bed allocation'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
//@Metadata.allowExtensions: true
define view entity ZMIS_BED_ALLOC_FINAL
as select from ZHIMS_I_IPD_BED_ITEM 
//  association [1] to ZHIMS_I_ZIPD_FBILL_HDR   as _pbill on  $projection.PatientId = _pbill.PatientId
//                                                        and $projection.AdmId     = _pbill.AdmId
//  association [1] to ZHIMS_I_IPD_ADM as _adm on  $projection.PatientId = _adm.patient_id
//                                                         and $projection.AdmId = _adm.adm_id
////                                                         and $projection.alloc_bed = _ipbed.Presentbed
//  association [1] to ZHIMS_I_ZBED_MASTER_DTLD as _dtbed on  $projection.Changablebedid = _dtbed.Bedid
{
//      @UI.hidden: true
  key PatientId,
  key AdmId,
  key ( max(SlNo ) ) as slno
//      _adm.full_name,
////      BedId,
//      Changablebedid
//      @UI.hidden: true
//      _adm.payer,
////      @UI.hidden: true
//      _adm.payeruhid,
//      @UI.hidden: true
//      _pbill.IpdBill,
//      _dtbed.WardDesc,
//      _dtbed.Availability,
//      _pbill.Status,
//      _pbill,
//      _adm,
//      _dtbed
//      _child
} group by PatientId, AdmId
//             _adm.full_name, Changablebedid, _adm.payer, _adm.payeruhid,
//            _pbill.IpdBill, _dtbed.WardDesc, _dtbed.Availability, _pbill.Status


