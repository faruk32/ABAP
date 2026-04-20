@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection Consumption for Dialysis Note'
@Metadata.ignorePropagatedAnnotations: true
@Search.searchable: true
@Metadata.allowExtensions: true

define root view entity ZYDIALYSIS_C_NOTES
  provider contract transactional_query
  as projection on ZYDIALYSIS_I_NOTES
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
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_VASCULAR_ACCESS', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Vascular,
      TotalNumber,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DIALYSER', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Dialyser,
      StDate,
      NoUser,
      DisDate,
      WeightDia,
      Temperature,
      WeightGain,
      Machine,
      Heparin,
      Bolus,
      Infusion,
      StartBy,
      AssisBy,
      StTime,
      EndTime,
      HrDialysis,
      DryWeight,
      PostWeight,
      LossWeight,
      ClosedBy,
      SigNur,
      SigTech,
      Date1,
      Time1,
      Date2,
      Time2,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Vitals,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PAT_WALK', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      PatWalk,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_CONDIS', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      CondDis,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DISCRT', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      DisCrt,
      SigDoctor,
      Date3,
      Time3,
      Note,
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
      _Orders : redirected to composition child ZYDIALYSIS_C_ORDERS
}
