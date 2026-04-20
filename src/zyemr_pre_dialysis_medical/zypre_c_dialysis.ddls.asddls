@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection Consumption for Pre Dialysis'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true

define root view entity ZYPRE_C_DIALYSIS
provider contract transactional_query
  as projection on ZYPRE_I_DIALYSIS
{
      @UI.hidden: true
  key Zuuid,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ADM_INFO_V2', element: 'AdmId' },useForValidation: true}]
    //      @EndUserText.label: 'Admission Id'
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    @Search.defaultSearchElement: true
    @UI.selectionField: [{ position: 10 }]
  key AdmId,
      PatientId,
      PatientName,
      Age,
      Sex,
      Consultant,
      Zdate,
      ChiefComp,
      RevSystem,
      PainScr,
      ReaAdm,
      DocNm,
      Date1,
      Time1,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'Filename',
      contentDispositionPreference: #INLINE }
      Attachment,
      @Semantics.mimeType: true
      Mimetype,
      Filename,
      Zcreatedby,
      Zcreatedat,
      Zchangedby,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _Orders : redirected to composition child ZYPRE_C_ORDERS
}
