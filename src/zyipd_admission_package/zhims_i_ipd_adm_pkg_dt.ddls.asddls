@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for IPD Admission PKG DT'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_ADM_PKG_DT as select from zipd_adm_pack_dt
association to parent ZHIMS_I_IPD_ADM_PKG_HDR as _hdr on $projection.zuuid = _hdr.zuuid 
and $projection.patient_id = _hdr.patient_id
                                                      and $projection.admpack = _hdr.admpack
                                                      and $projection.adm_id = _hdr.adm_id
{
    key zuuid,
    key adm_id,
    key patient_id,
    key admpack,
    key item_no,
    bill_head,
    first_day,    
    last_day,
   cuky_field,
    @Semantics.amount.currencyCode: 'cuky_field'
    limit,
    zlcllastchanged,
    zlastchanged,
    _hdr
}
