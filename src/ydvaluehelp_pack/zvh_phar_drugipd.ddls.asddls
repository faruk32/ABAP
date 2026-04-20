@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'value help for ipd medicine'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true

define view entity zvh_phar_drugipd
  as select from zvh_phar_drug
  // association [1] to I_MaterialDocumentItem_2 as _reversal      on  $projection.Material = _reversal.ReversedMaterialDocument
  //                                                                and $projection.Batch    = _reversal.Batch
{
                 @UI.hidden: true
                 @DefaultAggregation: #COUNT_DISTINCT
  key            Material,
                 @UI.hidden: true
                 @DefaultAggregation: #COUNT_DISTINCT
  key            MaterialDocument,
                 @UI.hidden: true
                 @DefaultAggregation: #COUNT_DISTINCT
  key            MaterialDocumentItem,
                 @UI.hidden: true
                 @DefaultAggregation: #COUNT_DISTINCT
  key            MaterialDocumentYear,
                 @EndUserText.label: 'Batch'
                 @UI.selectionField: [{ position: 30 }]
                 @UI.fieldGroup: [{ position: 30, label: 'Batch' }]
                 @UI.identification: [{ position: 30 }]
  key            Batch,
                 @UI.hidden: true
  key            Plant,
  key            StorageLocation,
                 @UI.hidden: true
  key            MaterialBaseUnit,
                 @Search.defaultSearchElement: true
                 @Search.fuzzinessThreshold: 0.7
                 @Search.ranking: #HIGH
                 @UI.lineItem: [{position: 9, label: 'Molecule', importance: #HIGH } ]
                 @UI.selectionField: [{ position: 9 }]
                 @EndUserText.label: 'Molecule'
                 @UI.fieldGroup: [{ position: 9, label: 'Molecule' }]
                 @UI.identification: [{ position: 9 }]
  key            Moleculename,
                 @UI.lineItem: [{position: 10, label: 'Medicine', importance: #HIGH } ]
                 @UI.selectionField: [{ position: 10 }]
                 @EndUserText.label: 'Medicine'
                 @UI.fieldGroup: [{ position: 10, label: 'Medicine' }]
                 @UI.identification: [{ position: 10 }]
                 @Search.defaultSearchElement: true
                 @Search.fuzzinessThreshold: 0.7
                 @Search.ranking: #HIGH
                 @ObjectModel.text.element: [ 'Qty' ]
  key            Description,
                 @EndUserText.label: 'Drug Form'
                 @UI.lineItem: [{position: 11, label: 'Drug Form', importance: #HIGH } ]
                 @UI.selectionField: [{ position: 11 }]
                 @UI.fieldGroup: [{ position: 11, label: 'Drug Form' }]
                 @UI.identification: [{ position: 11 }]
  key            Productstatus,
                 @EndUserText.label: 'Expiry Date'
                 @DefaultAggregation: #COUNT_DISTINCT
  key            Expdate,
                 @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
                 @EndUserText.label: 'Stock Quantity'
                 @UI.lineItem: [{position: 12, label: 'Stock Quantity', importance: #HIGH } ]
                 @UI.selectionField: [{ position: 12 }]
                 @UI.fieldGroup: [{ position: 12, label: 'Stock Quantity', importance: #HIGH }]
                 @UI.identification: [{ position: 12 }]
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
  or StorageLocation = 'SLIP'
