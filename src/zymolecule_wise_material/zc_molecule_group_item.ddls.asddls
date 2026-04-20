@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Molecule wise Molecule Item'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_MOLECULE_GROUP_ITEM
  as projection on ZI_MOLECULE_GROUP_ITEM
{
  key Matnr,
  key Sfmolecule,
  key Location,
  key Slno,
      Chmatnr,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_Molecule_group', element: 'Moleculename' },
      additionalBinding: [{ localElement: 'Productstatus', element: 'Productstatus', usage: #RESULT }]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Moleculename,
      UnitField,
      @Semantics.quantity.unitOfMeasure : 'unitfield'
      Qty,
      Productstatus,
      ZcreatedBy,
      ZcreatedAt,
      ZchangedBy,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _parent : redirected to parent ZC_MOLECULE_GROUP
}
