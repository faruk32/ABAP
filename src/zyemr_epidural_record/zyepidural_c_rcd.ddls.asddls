@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection Consumption for Epidural RCD'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true

define root view entity ZYEPIDURAL_C_RCD
  provider contract transactional_query
  as projection on ZYEPIDURAL_I_RCD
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
      Ztime,
      Dia,
      Prcnm,
      Date1,
      Time1,
      Prcdby,
      Cse,
      Pos,
      Spa,
      Tech,
      Depth,
      Skin,
      Attempt,
      Pares,
      Detail1,
      Solution,
      Anyoth1,
      Anyoth2,
      Delivery,
      Time2,
      Apgr,
      Svd,
      Detail2,
      CathRemBy,
      PatSat,
      DocSig,
      DocNm,
      DocDt,
      DocTm,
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
      _table : redirected to composition child ZYEPIDURAL_C_TABLE
}
