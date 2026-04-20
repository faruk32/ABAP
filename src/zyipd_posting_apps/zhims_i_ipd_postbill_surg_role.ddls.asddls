@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for ZIPD_SURG_ROLE_I'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_POSTBILL_SURG_ROLE
  as select from zipd_surg_role_i
  association to ZHIMS_I_IPD_POBILL_HD_SURGERY        as _ROOT on  $projection.patientid = _ROOT.patient_id
                                                               and $projection.admid     = _ROOT.adm_id

  association to parent ZHIMS_I_IPD_PROBILL_SURG_DTLS as _HDR  on  $projection.patientid = _HDR.patientid
                                                               and $projection.admid     = _HDR.admid
                                                               and $projection.sydate    = _HDR.sydate
{
  key admid,
  key patientid,
  key itemno,
  key sydate,
      hosdoc,
      rolepl,
      cuky_field,
      @Semantics.amount.currencyCode :'Cuky_Field'
      fees,
      cancel_rsn,
      remarks,
      cancel,
      candt,
      cancelby,
      zcreatedby,
      zcreatedat,
      zchngdby,
      zlcllastchanged,
      zlastchanged,
      _HDR,
      _ROOT
}
