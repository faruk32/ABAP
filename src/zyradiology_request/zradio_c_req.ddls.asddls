@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Radiology Request'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZRADIO_C_REQ
  provider contract transactional_query
  as projection on ZRADIO_I_REQ
{
  key Zuuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ADM_INFO', element: 'AdmId' },useForValidation: true}]
      @EndUserText.label: 'Patient Code'
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
  key AdmId,
      Uhid,
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      PatientName,
      Age,
      Sex,
      Consultant,
      Doa,
      Appointment,
      EntryDate,
      EntryTime,
      RefConsultant,
      Report,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Pregnant,
      Lmp,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Mammography,
      MammoDescrip,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Xray,
      XrayDescrip,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Usg,
      UsgDescrip,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Ctscan,
      CtscanDescrip,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Mri,
      MriDescrip,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      Others,
      OthersDescrip,
      RadDose,
      Sec,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SPEC_INS', element: 'value_low' },useForValidation: true}]
      SpecInstruc,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      CorrPat,
      CorrPatDescrip,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      CorrSide,
      CorrSideDescrip,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      CorrProc,
      CorrProcDescrip,
      ClinicIndic,
      OtherExam,
      ReferSign,
      ReferDate,
      Authorized,
      AuthDate,
      Operator,
      OperDate,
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
      Zlastchanged
}
