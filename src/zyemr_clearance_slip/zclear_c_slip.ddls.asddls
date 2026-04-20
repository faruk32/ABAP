@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection Consumption Clearance Slip'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZCLEAR_C_SLIP
  provider contract transactional_query
  as projection on ZCLEAR_I_SLIP
{
      @UI.hidden: true
  key Zuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_PAT', element: 'PatientId' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key Patientid,
      Patientname,
      Consultant,
      AllocBed,
      payer,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DISCHARGE_TYPE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      discharge,
      zdate,
      ztime,
      PathSig,
      PathDate,
      PathTime,
      RadioSig,
      RadioDate,
      RadioTime,
      CadioSig,
      CadioDate,
      CadioTime,
      PhamSig,
      PhamDate,
      PhamTime,
      OtherSig,
      OtherDate,
      OtherTime,
      billingsig,
      billingdate,
      billingtime,
      ward,
      billdept,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
      contentDispositionPreference: #INLINE }
      Attachment,
      @Semantics.mimeType: true
      Mimetype,
      Filename,
      Zcreatedby,
      Zcreatedat,
      Zchangedby,
      Zlcllastchanged,
      Zlastchanged
}
