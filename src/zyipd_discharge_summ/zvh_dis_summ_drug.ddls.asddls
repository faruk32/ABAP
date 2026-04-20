@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Vh for IPD Dis Summ Drug Molecule'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_DIS_SUMM_DRUG
  as select from ZI_Molecule_group
{
      @UI.hidden: true
  key Matnr,
      @UI.hidden: true
  key Sfmolecule,
//      @UI.hidden: true
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @UI :{lineItem: [{ position: 20 }], selectionField: [{ position: 20 }]}
      @EndUserText.label: 'Material Description'
      Maktx,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @UI :{lineItem: [{ position: 30 }], selectionField: [{ position: 30 }]}
      Moleculename,
//      @Search.defaultSearchElement: true
//      @Search.fuzzinessThreshold: 0.7
//      @Search.ranking: #HIGH
//      @UI.hidden: true
      Moleculedes,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @UI :{lineItem: [{ position: 10 }], selectionField: [{ position: 10 }]}
      @EndUserText.label: 'Drug Form'
      Productstatus
}
