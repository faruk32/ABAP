@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZIPD_COST_IMP_MT'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZHIMS_I_IPD_COST_IMP_MT
  as select from zipd_cost_imp_mt
{
  key location        as Location,
  key matnr           as Matnr,
      sarvpackage     as Sarvpackage,
      matgrp          as Matgrp,
      @Semantics.user.createdBy: true
      zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat      as Zcreatedat,
      @Semantics.user.localInstanceLastChangedBy: true
      zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged
}
