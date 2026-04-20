@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for ZIPD_SPR'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_POSTBILL_SPR_HD
  as select from zipd_spr
  association to parent ZHIMS_I_IPD_POSTBILL_HD as _ROOT on  $projection.patientid = _ROOT.patient_id
                                                        and $projection.adm_id    = _ROOT.adm_id
  composition [*] of  ZHIMS_I_IPD_POSTBILL_SPR as _SPR                                                     
{
  key adm_id,
  key patientid,
  key sprno,
  key zdate,
      payerdes,
      payer,
      payeruhid,
      admissionid,
      name,
      manualrefno,
      ztime,
      zsystdate,
      zsysttime,
      refby,
      prepareby,
      attachment,
      mimetype,
      filename,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt:  true
      zlastchanged,
      _ROOT,
      _SPR
}
