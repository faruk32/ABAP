@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of pharmacy ipd service'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
define root view entity ZHIMS_I_PHAR_IPD_SERV
  as select from zphar_ipd_serv
{
  key molecule        as Molecule,
  key itemno          as Itemno,
      matnr           as Matnr,
      maktx           as Maktx,
      smatnr          as Smatnr,
      sarvpackage     as Sarvpackage,
      matgrp          as Matgrp,
      @Semantics.user.createdBy: true
      zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged
}
