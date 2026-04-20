@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cardio-Thoracic'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZOPD_C_CARDIO_THORACIC
  provider contract transactional_query
  as projection on ZOPD_i_CARDIO_thoracic
{
  key Zuuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },
         additionalBinding: [{ localElement: 'Patientid', element: 'PATIENTID' , usage: #RESULT },
                             { localElement: 'Patientname', element: 'PATIENTNAME' , usage: #RESULT },
                             { localElement: 'Gender', element: 'GENDER' , usage: #RESULT },
                             { localElement: 'Zage', element: 'Age' , usage: #RESULT },
                             { localElement: 'visitdate', element: 'bookdate', usage: #RESULT },
                             { localElement: 'doctorname', element: 'DOCTORNAME', usage: #RESULT },
                             { localElement: 'ZageUnit', element: 'Age_unit' , usage: #RESULT },
                             { localElement: 'Payername', element: 'PAYERNAME' , usage: #RESULT } ]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}

  key OpdBill,

      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Fetchm,
      Patientname,
      doctorname,
      Patientid,
      Gender,
      Zage,
      ZageUnit,
      Payername,
      visitdate,
      ZchiefComp,
      ZhistPrstIll,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZpainScrn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_score_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZpainScore,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_mngt_done_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZpainMngt,
      ZpainLoc,
      ZpainDura,
      ZpainChar,
      ZpainFreq,
      ZpastMedHist,
      ZfamilyHist,
      ZsocialHist,
      Zallergy,
      ZcurrMedi,
      ZphySbp,
      ZphySubp,
      ZphyPrr,
      ZphyRes,
      ZphyTemp,
      ZphyHt,
      ZphyWt,
      ZgapDeve,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_NUTRITION', element: 'value_low'},
        distinctValues: true
        }]
      ZgapNutri,
      @Consumption.valueHelpDefinition: [{ entity:{
       name: 'ZVH_PROGNOSIS', element: 'value_low'},
       distinctValues: true
       }]
      ZgapOthers,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZcardPalHrtNorm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZcadrAusHrtNorm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZcardMeaBpNorm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZexamCaroArtNorm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZexamAbdoAorNorm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZexamFemoArtNorm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZexamPeadPulNorm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZexamExtPeriNorm,
      ZcardAbnrmFnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZrespAreNorm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZrespAolNorm,
      ZrespAbnrmFnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZgasAswom,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZgasNhep,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZgasGn,
      ZgasAbnrmFnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZneuBamsi,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZneuOtpp,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZneuMn,
      ZneuAbnrmFnd,
      ZproDia,
      ZtreatInvPln,
      ZtreatMlt,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zhosp_required_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZtreatHosp,
      ZtreatExtmLen,
      Remarks,
      Ifother,
      Followdate,
      @Semantics.largeObject:{ mimeType: 'CtzMimetype', fileName: 'CtFilename',

      contentDispositionPreference: #INLINE }
      CtAttachment,
      @Semantics.mimeType: true
      CtzMimetype,
      CtFilename,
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
      _child : redirected to composition child ZOPD_C_CARD_THORA_MEDICINE
}
