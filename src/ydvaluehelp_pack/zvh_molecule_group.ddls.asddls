@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Molecule group'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define view entity zvh_molecule_group
  as select from ZI_Molecule_group
{
      @UI.hidden: true
  key Matnr,
      @UI.hidden: true
  key Sfmolecule,
      @UI.hidden: true
  key Location,
      //      @UI.hidden: true
      @EndUserText.label: 'Molecule Brand Name'
      Maktx,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      Moleculename,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      Moleculedes,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Formulation'
      Productstatus

}
