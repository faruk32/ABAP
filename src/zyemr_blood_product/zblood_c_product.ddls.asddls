@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection Consumption for Blood Product'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true

define root view entity ZBLOOD_C_PRODUCT
  provider contract transactional_query
  as projection on ZBLOOD_I_PRODUCT
{
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ADM_INFO_V2', element: 'AdmId' },useForValidation: true}]
      @EndUserText.label: 'Admission Id'
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @UI.selectionField: [{ position: 10 }]
  key Patienid,
      Patiennm,
      Age,
      Gender,
      Consultant,
      Zdate,
      Ztime,
      Date2,
      BlGrp,
      Component,
      Amount,
      NmUnit,
      BlUnit,
      ClDate,
      ExDate,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Phy1strn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Phy2ndrn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Con2strn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Con2ndrn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Patient1strn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Patient2ndrn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Blood1strn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Blood2ndrn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Abo1strn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Abo2ndrn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Padvise1strn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Padvise2ndrn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      AdminCheck,
      AdminLn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Baseline,
      B5minTime,
      B5minPulse,
      B5minTem,
      B5minRate,
      B5minBlood,
      B5minRemark,
      B10minTime,
      B10minPulse,
      B10minTem,
      B10minRate,
      B10minBlood,
      B10minRemark,
      B15minTime,
      B15minPulse,
      B15minTem,
      B15minRate,
      B15minBlood,
      B15minRemark,
      B30minTime,
      B30minPulse,
      B30minTem,
      B30minRate,
      B30minBlood,
      B30minRemark,
      B45minTime,
      B45minPulse,
      B45minTem,
      B45minRate,
      B45minBlood,
      B45minRemark,
      B60minTime,
      B60minPulse,
      B60minTem,
      B60minRate,
      B60minBlood,
      B60minRemark,
      B90minTime,
      B90minPulse,
      B90minTem,
      B90minRate,
      B90minBlood,
      B90minRemark,
      B120minTime,
      B120minPulse,
      B120minTem,
      B120minRate,
      B120minBlood,
      B120minRemark,
      B180minTime,
      B180minPulse,
      B180minTem,
      B180minRate,
      B180minBlood,
      B180minRemark,
      B240minTime,
      B240minPulse,
      B240minTem,
      B240minRate,
      B240minBlood,
      B240minRemark,
      ReactOccur,
      ComOccur,
      ObsOccur,
      Action,
      TransDate,
      TransTime,
      PostTime,
      PostPulse,
      PostTem,
      PostRate,
      PostBlood,
      PostTotal,
      Nurse1,
      Nurse2,
      NurseDate,
      ReviewNm,
      ReviewDate,
      ReviewTime,
      None,
      HemPain,
      HemFacial,
      HemPulse,
      HemTem,
      HemBp,
      HemUrine,
      AllerRash,
      AllerFacial,
      AllerRise,
      FebrileRaise,
      BacRigor,
      BacChest,
      BacPyrexia,
      BacHypo,
      BacGen,
      CirculatDysp,
      CircularTachy,
      CircularHyper,
      DocSig,
      DocDate,
      DocTime,
      NurSig,
      NurDate,
      NurTime,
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
