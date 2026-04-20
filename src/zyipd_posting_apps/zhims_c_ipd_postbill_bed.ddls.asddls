@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for IPD Bed'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@Search.searchable: true
//@ObjectModel.semanticKey: [ 'patient_id' ] // Key Field to be Bold
define root view entity ZHIMS_C_IPD_POSTBILL_BED
  provider contract transactional_query
  //    as projection on ZHIMS_I_IPD_BED2
  as projection on ZHIMS_I_IPD_POSTBILL_BED
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key PatientId,
  key AdmId,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      BedId,
      BedType,
      Ratetyp,
      Availability,
      EffDate,
      EffTime,
      CukyField,
      @Semantics.amount.currencyCode: 'CukyField'
      Bednetamount,
      @Semantics.user.createdBy: true
      Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
      @Semantics.user.lastChangedBy: true
      Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged,
      _child : redirected to composition child ZHIMS_C_IPD_POSTBILL_BED_ITEM
}
