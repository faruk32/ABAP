@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pharmacy material IPD Posting & patient'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_PHARMACY_IPD
  as select from zvh_phar_drug
{
@UI.hidden: true
  key MaterialDocumentYear,
  @UI.hidden: true
  key MaterialDocument,
  @UI.hidden: true
  key MaterialDocumentItem,
  @UI.hidden: true
  key Plant,
  @UI.hidden: true
  key StorageLocation,
  @UI.hidden: true
  key MaterialBaseUnit,
  key Material, //material code
  @UI.hidden: true
  key Batch,
  @UI.hidden: true
  key Moleculename,
  @UI.hidden: true
  key Expdate,
  key Description, //material
      'PHARMACY' as SBBILHEAD,
      'PHARMACY' as BILHEAD,
      'ZPHAR'    as MATGROUP,
      deletflag,
      CUKY,
      Price, // RATE

      _deletation,
      _MATERIAL,
      _molecule
}where StorageLocation = 'KLIP'
