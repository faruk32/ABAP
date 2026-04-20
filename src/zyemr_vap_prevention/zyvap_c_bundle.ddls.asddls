@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption for Vap Bundle Prevention'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true

define root view entity ZYVAP_C_BUNDLE
provider contract transactional_query
  as projection on ZYVAP_I_BUNDLE
{
@UI.hidden: true
  key Zuuid,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ADM_INFO_V2', element: 'AdmId' },useForValidation: true}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    @Search.defaultSearchElement: true
    @UI.selectionField: [{ position: 10 }]
  key PatientCode,
      PatientId,
      PatientName,
      Age,
      Sex,
      Consultant,
      Zdate,
      Ztime,
      IntDate,
      ExtDate,
      VenDate,
      DisDate,
      Hand,
      Asphi,
      Cuff,
      DocNm,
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
      _Orders : redirected to composition child ZYVAP_C_ORDER
}
