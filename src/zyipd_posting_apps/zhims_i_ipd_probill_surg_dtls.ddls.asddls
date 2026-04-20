@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View For Posting Bill Surgery Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZHIMS_I_IPD_PROBILL_SURG_DTLS
  as select from zipd_surg_hdr
  association to parent ZHIMS_I_IPD_POBILL_HD_SURGERY as _ROOT on  $projection.patientid = _ROOT.patient_id
                                                               and $projection.admid     = _ROOT.adm_id
  composition [*] of ZHIMS_I_IPD_POSTBILL_SURG_DRUG   as _SURGDR
  composition [*] of ZHIMS_I_IPD_POSTBILL_SURG_MATE   as _SURGMA
  composition [*] of ZHIMS_I_IPD_POSTBILL_SURG_ROLE   as _SURGRO
  composition [*] of ZHIMS_I_IPD_POSTBILL_SURG_PRO    as _SURGPR
  //composition of taet_data_source_name as _association_name
{
  key admid,
  key patientid,
  key sydate,
      typeof,
      patname,
      des,
      medmovdoc,
      sytime,
      sursdat,
      surstime,
      suredat,
      suretime,
      cuky_field,
      @Semantics.amount.currencyCode: 'cuky_field'
      surgeon,
      @Semantics.amount.currencyCode: 'cuky_field'
      anesthetist,
      @Semantics.amount.currencyCode: 'cuky_field'
      assistant,
      @Semantics.amount.currencyCode: 'cuky_field'
      othspc,
      orgunit,
      durgpre,
      @Semantics.amount.currencyCode: 'cuky_field'
      drugamt,
      @Semantics.amount.currencyCode: 'cuky_field'
      netamt,
      @Semantics.amount.currencyCode: 'cuky_field'
      cancelamt,
      zcreatedby,
      zcreatedat,
      zchngdby,
      zlcllastchanged,
      zlastchanged,
      _SURGDR,
      _SURGMA,
      _SURGRO,
      _ROOT,
      _SURGPR
      //    _association_name // Make association public
}
