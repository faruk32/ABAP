@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'value help for opd medicine'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true

define view entity zvh_phar_drugopd
  as select from zvh_phar_drug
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
                 @DefaultAggregation: #COUNT_DISTINCT
  key            Batch,
                 @UI.hidden: true
                 @DefaultAggregation: #COUNT_DISTINCT
  key            Plant,
                 @DefaultAggregation: #COUNT_DISTINCT
  key            StorageLocation,
                 @DefaultAggregation: #COUNT_DISTINCT
                 @UI.hidden: true
  key            MaterialBaseUnit,
                 @UI.hidden: true
                 @Search.defaultSearchElement: true
                 @Search.fuzzinessThreshold: 0.7
                 @Search.ranking: #LOW
                 @DefaultAggregation: #COUNT_DISTINCT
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
                 @DefaultAggregation: #COUNT_DISTINCT
  key            Description,
                 @EndUserText.label: 'Expiry Date'
                 @DefaultAggregation: #COUNT_DISTINCT
  key            Expdate,
                 @UI.hidden: true
                 concat( Material, concat(Batch, concat(Plant, concat(StorageLocation, concat(Description, Expdate))))) as UniqueKey,
                 DebitCreditCode,


                 @EndUserText.label: 'Drug Form'
                 @UI.lineItem: [{position: 11, label: 'Drug Form', importance: #HIGH } ]
                 @UI.selectionField: [{ position: 11 }]
                 @UI.fieldGroup: [{ position: 11, label: 'Drug Form' }]
                 @UI.identification: [{ position: 11 }]
                 Productstatus,
                 @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
                 @EndUserText.label: 'Stock Quantity'
                 @UI.lineItem: [{position: 12, label: 'Stock Quantity', importance: #HIGH } ]
                 @UI.selectionField: [{ position: 12 }]
                 @UI.fieldGroup: [{ position: 12, label: 'Stock Quantity', importance: #HIGH }]
                 @UI.identification: [{ position: 12 }]
                 Qty,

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
     StorageLocation = 'KLOP'
  or StorageLocation = 'SLOP'
