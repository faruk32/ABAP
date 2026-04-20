@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Molecule Group with short key'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZC_MOLECULE_GROUP
  provider contract transactional_query
  as projection on ZI_Molecule_group
{

  key Matnr,
  key Sfmolecule,
//      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_USR_LOCATION', element: 'value_low' },useForValidation: true}]
//      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key Location,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      Maktx,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      Moleculename,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @UI.multiLineText: true
      Moleculedes,
      Productstatus,
      DrugType,
      LeadTime,
      OrderingCost,

      @Semantics.user.createdBy: true
      ZcreatedBy,
      @Semantics.systemDateTime.createdAt: true
      ZcreatedAt,
      @Semantics.user.lastChangedBy: true
      ZchangedBy,
      //      @Semantics.user.lastChangedBy: true
      //      zchngdat        as ZchngdAt,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged,
      _child : redirected to composition child ZC_MOLECULE_GROUP_ITEM
}
