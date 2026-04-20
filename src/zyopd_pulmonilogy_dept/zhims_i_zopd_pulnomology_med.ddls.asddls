@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of Pulmonology Medicine'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_ZOPD_PULNOMOLOGY_MED
  as select from zopd_pulmono_med
  association to parent ZHIMS_I_ZOPD_PULMONOLOGY as _parent on  $projection.Zuuid   = _parent.Zuuid
                                                        and $projection.Opdbill = _parent.Opdbill
{
  key zuuid           as Zuuid,
  key opdbill         as Opdbill,
  key slno            as Slno,
  fetchm           as fetchm,
      medcinname      as Medcinname,
      molecule        as Molecule,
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
      @Semantics.user.lastChangedBy: true
      zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged,
      _parent
}
