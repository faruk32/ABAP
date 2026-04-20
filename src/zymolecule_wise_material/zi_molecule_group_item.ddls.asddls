@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Molecule wise Mole Item'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_MOLECULE_GROUP_ITEM
  as select from zmole_i
  association to parent ZI_Molecule_group as _parent on  $projection.Sfmolecule = _parent.Sfmolecule
                                                     and $projection.Location   = _parent.Location
                                                     and $projection.Matnr      = _parent.Matnr

{
  key matnr           as Matnr,
  key sfmolecule      as Sfmolecule,
  key location        as Location,
  key slno            as Slno,
      chmatnr         as Chmatnr,
      moleculename    as Moleculename,
      unit_field      as UnitField,
      @Semantics.quantity.unitOfMeasure : 'unitfield'
      qty             as Qty,
      productstatus   as Productstatus,
      @Semantics.user.createdBy: true
      zcreatedby      as ZcreatedBy,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat      as ZcreatedAt,
      @Semantics.user.lastChangedBy: true
      zchngdby        as ZchangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged,
      _parent
}
