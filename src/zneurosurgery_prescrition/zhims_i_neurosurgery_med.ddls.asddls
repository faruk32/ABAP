@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View for Neurosurgery Medicine'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_NEUROSURGERY_MED as select from zneurs_pres_med
association to parent ZOPD_I_NEUROSURGERY as _presc on $projection.Opdbill = _presc.opdbill
                                            and   $projection.zuid = _presc.zuid
{
    key zuid as zuid,
    key opd_bill as Opdbill,
    key slno as Slno,
      medcinname      as Medcinname,
      route           as Route,
      dosage          as Dosage,
      value           as Value,
      duration        as Duration,
      zwhen           as Zwhen,
      note            as Note,
      @Semantics.user.createdBy: true
      zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat      as Zcreatedat,
      @Semantics.user.localInstanceLastChangedBy: true
      zchngdby        as zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged,
      _presc
}
