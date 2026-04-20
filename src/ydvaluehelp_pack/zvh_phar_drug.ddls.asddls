@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for pharmacy drug batch'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ]  } */
define view entity zvh_phar_drug
  as select distinct from ZVH_STOCK_QUANTITY
  association [1] to ZI_Molecule_group as _molecule   on  $projection.Material = _molecule.Matnr
                                                      and $projection.Plant    = _molecule.plant
  //                                                                    and _molecule.Moleculename is not initial


  association [1] to ZDRUGS_PRICE      as _MATERIAL   on  $projection.Material               = _MATERIAL.Material
                                                      and $projection.Batch                  = _MATERIAL.Batch
                                                      and $projection.StorageLocation        = _MATERIAL.StorageLocation
                                                      and _MATERIAL.MaterialDocumentItemText is not initial
                                                      and _MATERIAL.DebitCreditCode          = 'S'

  //                                                             and _MATERIAL.IsCompletelyDelivered is initial
  association [1] to I_Product         as _deletation on  $projection.Material = _deletation.Product
  //    association [0..1] to ZVH_PHAR_MAT as _text on $projection.Matnr = _text.Product
{
  key          _MATERIAL.MaterialDocumentYear     as MaterialDocumentYear,
  key          _MATERIAL.MaterialDocument         as MaterialDocument,
  key          _MATERIAL.MaterialDocumentItem     as MaterialDocumentItem,
  key          Plant,
  key          StorageLocation,
               @UI.hidden: true
  key          MaterialBaseUnit,


               //         @UI.lineItem: [{position: 10, label: 'Material No', importance: #HIGH } ]
               //         @UI.selectionField: [{ position: 10 }]
               //         @EndUserText.label: 'Material No'
               //         @UI.fieldGroup: [{ position: 10, label: 'Material No' }]
               //         @UI.identification: [{ position: 10 }]
               @UI.hidden: true
               @EndUserText.label: 'Medicine No'
  key          Material,
               @EndUserText.label: 'Batch'
               @UI.selectionField: [{ position: 30 }]
               @UI.fieldGroup: [{ position: 30, label: 'Batch' }]
               @UI.identification: [{ position: 30 }]
  key          Batch,
               @Search.defaultSearchElement: true
               @Search.fuzzinessThreshold: 0.7
               @Search.ranking: #HIGH
  key          _molecule.Moleculename             as Moleculename,
               @EndUserText.label: 'Expiry Date'
  key          _MATERIAL.ShelfLifeExpirationDate  as Expdate,


               @UI.lineItem: [{position: 10, label: 'Medicine', importance: #HIGH } ]
               @UI.selectionField: [{ position: 10 }]
               @EndUserText.label: 'Medicine'
               @UI.fieldGroup: [{ position: 10, label: 'Medicine' }]
               @UI.identification: [{ position: 10 }]
               @Search.defaultSearchElement: true
               @Search.fuzzinessThreshold: 0.7
               @Search.ranking: #HIGH
               @ObjectModel.text.element: [ 'Qty' ]
  key          _molecule.Maktx                    as Description,
               @UI.hidden: true
               _MATERIAL. DebitCreditCode,

               @EndUserText.label: 'Drug Form'
               @UI.selectionField: [{ position: 20 }]
               @UI.fieldGroup: [{ position: 20, label: 'Drug Form' }]
               @UI.identification: [{ position: 20 }]
               _molecule.Productstatus,


               @EndUserText.label: 'Stock Quantity'
               @UI.lineItem: [{position: 11, label: 'Stock Quantity', importance: #HIGH } ]
               @UI.selectionField: [{ position: 11 }]
               @UI.fieldGroup: [{ position: 11, label: 'Stock Quantity', importance: #HIGH }]
               @UI.identification: [{ position: 11 }]

               @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
               total                              as Qty,
               _deletation.IsMarkedForDeletion    as deletflag,
               _MATERIAL.CompanyCodeCurrency      as CUKY,
               @EndUserText.label: 'Price'
               _MATERIAL.MaterialDocumentItemText as Price,
               @UI.hidden: true

               _molecule,

               _MATERIAL,
               _deletation



               //I_StockQuantityCurrentValue_2
               //I_MaterialDocumentItem_2

}
where
      total                              >  0
  and _molecule.Moleculename             is not initial
  and _MATERIAL.MaterialDocumentItemText is not initial
  and _MATERIAL.ShelfLifeExpirationDate  >= $session.system_date
  and _MATERIAL.DebitCreditCode          =  'S'
  and _deletation.IsMarkedForDeletion    != 'X'
