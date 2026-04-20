@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection VZiew for OPD Cardiology'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZOPD_C_CARDIOLOGY
  provider contract transactional_query
  as projection on ZOPD_I_CARDIOLOGY
{
  key Zuuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },
         additionalBinding: [{ localElement: 'ZpatientId', element: 'PATIENTID' , usage: #RESULT },
                             { localElement: 'PatientName', element: 'PATIENTNAME' , usage: #RESULT },
                             { localElement: 'Gender', element: 'GENDER' , usage: #RESULT },
                             { localElement: 'Zage', element: 'Age' , usage: #RESULT },
                             { localElement: 'zbilldate', element: 'bookdate' , usage: #RESULT },
                             { localElement: 'doctorname', element: 'DOCTORNAME' , usage: #RESULT },
                             { localElement: 'ZageUnit', element: 'Age_unit' , usage: #RESULT },
                             { localElement: 'PayerName', element: 'PAYERNAME' , usage: #RESULT } ]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key OpdBill,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      predata,
      PatientName,
      doctorname,
      ZpatientId,
      Gender,
      Zage,
      ZageUnit,
      PayerName,
      zbilldate,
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
      @UI.multiLineText: true
      zphynote,
      ZgapDeve,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_NUTRITION', element: 'value_low'},
        distinctValues: true
        }]
      ZgapNutri,
      ZgapOthers,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_PROGNOSIS', element: 'value_low'},
        distinctValues: true
        }]
      zgapprognosis,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZcardPalHrtNorm,
      ZcardPalHrtAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZcadrAusHrtNorm,
      ZcadrAusHrtAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZcardMeaBpNorm,
      ZcardMeaBpAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZexamCaroArtNorm,
      ZexamCaroArtAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZexamAbdoAorNorm,
      ZexamAbdoAorAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZexamFemoArtNorm,
      ZexamFemoArtAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZexamPeadPulNorm,
      ZexamPeadPulAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZexamExtPeriNorm,
      ZexamExtPeriAbnrm,
      ZcardAbnrmFnd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZrespAreNorm,
      ZrespAreAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpalpation_heart_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZrespAolNorm,
      ZrespAolAbnrm,
      ZrespAbnrmFnd,
      Zosef,
      ZproDia,
      ZtreatInvPln,
      ZtreatMlt,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zhosp_required_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZtreatHosp,
      ZtreatExtmLen,
      Remarks,
      Others,
      Fdate,
      @Semantics.largeObject:{ mimeType: 'CardMimeType', fileName: 'CardFileName',

      contentDispositionPreference: #INLINE }
      CardAttachment,
      CardMimeType,
      CardFileName,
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
      _parent : redirected to composition child ZOPD_C_CARDIO_MEDICINE
}
