@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View for payer wise ser rate- Header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZC_PAYER_RATE_HD
  provider contract transactional_query
  as projection on ZI_PAYER_RATE_HD

{
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_PAYER_UHID', element: 'CustomerAccountGroup'},
              additionalBinding: [
              { localElement: 'uhid', element: 'Payerid' , usage: #FILTER },
              { localElement: 'name', element: 'CustomerName' , usage: #FILTER }
              ] }]
  key payer,
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_PAYER_UHID', element: 'Payerid'},
            additionalBinding: [
            { localElement: 'payer', element: 'CustomerAccountGroup' , usage: #RESULT },
            { localElement: 'name', element: 'CustomerName' , usage: #RESULT }] }]
  key uhid,
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_PAYER_UHID', element: 'CustomerName'}}]
      //            additionalBinding: [{ localElement: 'payer', element: 'CustomerAccountGroup' , usage: #RESULT },
      //            { localElement: 'name', element: 'CustomerFullName' , usage: #RESULT }] }]
      name,
      @Semantics.largeObject:
            { mimeType: 'sermimeType',
            fileName: 'serfilename',
            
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
      /* Associations */
      _child : redirected to composition child ZC_PAYER_RATE_ITEM,
      _bed   : redirected to composition child ZC_PAYER_BED_ITEM,
      _doc   : redirected to composition child ZC_PAYER_DOC_ITEM,
      _ot    : redirected to composition child ZC_PAYER_OT_ITEM

}
