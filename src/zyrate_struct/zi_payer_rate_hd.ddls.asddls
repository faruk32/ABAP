@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for payer wise serrate header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define root view entity ZI_PAYER_RATE_HD
  as select from zpayer_rate_hd
  composition [*] of ZI_PAYER_RATE_ITEM as _child
  composition [*] of ZI_PAYER_BED_ITEM  as _bed
  composition [*] of ZI_PAYER_DOC_ITEM  as _doc
  composition [*] of ZI_PAYER_OT_ITEM   as _ot

{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key payer,
      @EndUserText.label:'Payer Id'
      @ObjectModel.text.element: [ 'name' ]
  key uhid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      name,
      @Semantics.largeObject:
            { mimeType: 'sermimeType',
            fileName: 'serfilename',
//            acceptableMimeTypes: [ 'text/csv' ],
            contentDispositionPreference: #INLINE } // This will store the File into our table
      serattachment,
      @Semantics.mimeType: true
      sermimetype,
      serfilename,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchangedby,
      //local ETag field --> OData ETag
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      //total ETag field
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,


      _child,
      _bed,
      _doc,
      _ot


}
