@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'IPD Sugery Drug Material'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
//@Search.searchable: true
define view entity YVH_IPD_SURG_DRUG_MATE
  as select from zvh_phar_drug
{
                  @UI.hidden: true
                  @DefaultAggregation: #COUNT_DISTINCT
  key             Material,
                  @UI.hidden: true
                  @DefaultAggregation: #COUNT_DISTINCT
  key             MaterialDocument,
                  @UI.hidden: true
                  @DefaultAggregation: #COUNT_DISTINCT
  key             MaterialDocumentItem,
                  @UI.hidden: true
                  @DefaultAggregation: #COUNT_DISTINCT
  key             MaterialDocumentYear,
                  @Search.defaultSearchElement: true
                  @Search.fuzzinessThreshold: 0.7
                  @Search.ranking: #HIGH
                  @EndUserText.label: 'Batch'
                  @UI.selectionField: [{ position: 30 }]
                  @UI.fieldGroup: [{ position: 30, label: 'Batch' }]
                  @UI.identification: [{ position: 30 }]
  key             Batch,
                  @EndUserText.label: 'Expiry Date'
                  @DefaultAggregation: #COUNT_DISTINCT
  key             Expdate,
                  @EndUserText.label: 'Storage Location'
                  @UI.selectionField: [{ position: 30 }]
                  @UI.fieldGroup: [{ position: 30, label: 'Storage Location' }]
                  @UI.identification: [{ position: 30 }]
  key             StorageLocation,
                  @UI.hidden: true
  key             Plant,

                  @UI.hidden: true
  key             MaterialBaseUnit,
                  @UI.hidden: true
                  @Search.defaultSearchElement: true
                  @Search.fuzzinessThreshold: 0.7
                  @Search.ranking: #HIGH
                  @UI.lineItem: [{position: 9, label: 'Molecule', importance: #HIGH } ]
                  @UI.selectionField: [{ position: 9 }]
                  @EndUserText.label: 'Molecule'
                  @UI.fieldGroup: [{ position: 9, label: 'Molecule' }]
                  @UI.identification: [{ position: 9 }]
  key             Moleculename,
                  @Search.defaultSearchElement: true
                  @Search.fuzzinessThreshold: 0.7
                  @Search.ranking: #HIGH
                  @UI.lineItem: [{position: 10, label: 'Medicine', importance: #HIGH } ]
                  @UI.selectionField: [{ position: 10 }]
                  @EndUserText.label: 'Medicine'
                  @UI.fieldGroup: [{ position: 10, label: 'Medicine' }]
                  @UI.identification: [{ position: 10 }]
                  //                 @ObjectModel.text.element: [ 'Qty' ]
  key             Description,
                  @UI.hidden: true
                  @EndUserText.label: 'Drug Form'
                  @UI.lineItem: [{position: 11, label: 'Drug Form', importance: #HIGH } ]
                  @UI.selectionField: [{ position: 11 }]
                  @UI.fieldGroup: [{ position: 11, label: 'Drug Form' }]
                  @UI.identification: [{ position: 11 }]
  key             Productstatus,

                  @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
                  @EndUserText.label: 'Stock Quantity'
                  //                 @UI.lineItem: [{position: 12, label: 'Stock Quantity', importance: #HIGH } ]
                  //                 @UI.selectionField: [{ position: 12 }]
                  //                 @UI.fieldGroup: [{ position: 12, label: 'Stock Quantity', importance: #HIGH }]
                  //                 @UI.identification: [{ position: 12 }]
                  Qty,
                  @UI.hidden: true

                  DebitCreditCode,

                  //          qty - _reversal.QuantityInEntryUnit as stock,
                  //          cast(stock as abap.fltp),
                  @EndUserText.label: 'Price'
                  Price,
                  @EndUserText.label: 'Currency'
                  @UI.hidden: true
                  CUKY,

                  /* Associations */
                  _molecule,
                  _MATERIAL
}
where
     StorageLocation = 'KLIP'
  or StorageLocation = 'KGOT'
  or StorageLocation = 'CLAB'
  or StorageLocation = 'CTVS'
  or StorageLocation = 'SGOT'
  or StorageLocation = 'SLAB'
  or StorageLocation = 'STVS'

//  and _MATERIAL.MaterialDocumentItemText is not initial
//  and Qty                                > 0
