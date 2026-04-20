@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for zphar_indent_itm'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_PHAR_INDENT_ITM
  as projection on ZHIMS_I_PHAR_INDENT_ITM
{
      //    @Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_C_PATIENT_REG', element: 'zpatient_id' }}]
      //    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key Paitentid,
  key Indno,
  key Admid,
  key Itemno,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_Molecule_group', element: 'Moleculename' },
      additionalBinding: [{ localElement: 'matnr', element: 'Matnr', usage:  #RESULT },
                          { localElement: 'sfmolecule', element: 'Sfmolecule', usage:  #RESULT },
                          { localElement: 'location', element: 'Location', usage:  #RESULT }]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Molecule,
      matnr,
      sfmolecule,
      location,
      QuanField,
      @Semantics.quantity.unitOfMeasure: 'QuanField'
      Qty1,
      Smatnr,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_MOLECULE_IPDSERV', element: 'Sarvpackage' },
      additionalBinding: [{ localElement: 'Smatnr', element: 'Smatnr', usage:  #RESULT },
                          { localElement: 'Molecule', element: 'Molecule', usage:  #FILTER },
                          { localElement: 'Smatgrp', element: 'Matgrp', usage:  #RESULT }
                          ]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Servpackage,
      Smatgrp,
      serflag,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.createdAt: true
      Zlastchanged,
      /* Associations */
      _parent : redirected to parent ZHIMS_C_PHAR_INDENT_HDR
}
