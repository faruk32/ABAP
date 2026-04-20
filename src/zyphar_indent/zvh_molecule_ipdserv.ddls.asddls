@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Mapping Molecule with IPD Service'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZVH_MOLECULE_IPDSERV
  as select from ZHIMS_I_PHAR_IPD_SERV
{
      @UI.hidden: true
  key Molecule,
      @UI.hidden: true
  key Itemno,
      @UI.hidden: true
      Matnr,
      @UI.hidden: true
      Maktx,
      Smatnr,
      Sarvpackage,
      Matgrp
}
