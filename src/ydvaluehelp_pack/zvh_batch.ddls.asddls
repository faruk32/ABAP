@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Batch'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_BATCH as select from I_Batch
{
    key Plant,
    key Material,
    key Batch,
    BatchIsMarkedForDeletion,
    MatlBatchIsInRstrcdUseStock,
    Supplier,
    BatchBySupplier,
    CountryOfOrigin,
    RegionOfOrigin,
    MatlBatchAvailabilityDate,
    ShelfLifeExpirationDate,
    ManufactureDate,
    NextInspectionDate,
    LastGoodsReceiptDate,
    FreeDefinedDate1,
    FreeDefinedDate2,
    FreeDefinedDate3,
    FreeDefinedDate4,
    FreeDefinedDate5,
    FreeDefinedDate6,
    BatchCertificationDate,
    DefinitionOfBatchLevel,
    IsSubordinateBatch,
    BatchIdentifyingPlant,
    CreationDateTime,
    LastChangeDateTime,
    ClfnObjectInternalID,
    BatchExtWhseMgmtInternalId,
    StockSegment,
    ExportAndImportProductGroup,
    InventoryValuationType,
    /* Associations */
    _ClfnObjectCharcValForKeyDate,
    _ClfnObjectClassForKeyDate,
    _CountryOfOrigin,
    _Material,
    _Plant,
    _Product,
    _RegionOfOrigin,
    _Supplier
}
