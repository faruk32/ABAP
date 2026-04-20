@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Endocrinology'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZOPD_C_ENDOCRINOLOGY
  provider contract transactional_query
  as projection on ZOPD_I_ENDOCRINOLOGY
{
  key Zuuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },
         additionalBinding: [{ localElement: 'Patientid', element: 'PATIENTID' , usage: #RESULT },
                             { localElement: 'Patientname', element: 'PATIENTNAME' , usage: #RESULT },
                             { localElement: 'Gender', element: 'GENDER' , usage: #RESULT },
                             { localElement: 'Zage', element: 'Age' , usage: #RESULT },
                             { localElement: 'zdate', element: 'bookdate' , usage: #RESULT },    
                             { localElement: 'ZageUnit', element: 'Age_unit' , usage: #RESULT },
                             { localElement: 'doctorname', element: 'DOCTORNAME' , usage: #RESULT },
                             { localElement: 'Payername', element: 'PAYERNAME' , usage: #RESULT } ]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key OpdBill,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      prev_data,
      Patientname,
      Patientid,
      Gender,
      Zage,
      ZageUnit,
      Payername,
      doctorname,
      zdate,
      ZchiefComp,
      ZhistPrstIll,
      zallregypro,
//      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
//      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZpainScrn,
//      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_score_vh', element: 'text' },useForValidation: true}]
//      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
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
      ZcurrMedi,
      ZphySbp,
      ZphySubp,
      ZphyPrr,
      ZphyRes,
      ZphyTemp,
      ZphyHt,
      ZphyWt,
      ZphyBmi,
      ZphyWc,
      ZphyRhy,
      Zphynote,
      ZgapDeve,
      ZgapNutri,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_PROGNOSIS', element: 'value_low'},
        distinctValues: true
        }]
      ZgapOthers,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Ztenmas,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Znthon,
      ZneckAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Znean,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zoeeactm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zaoh,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zionmsat,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zioltag,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zeoo,
      ZearAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Ziob,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zpobaa,
      ZchestAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Ziocal,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zeopai,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zoeoodaps,
      ZeyeAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Znre,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zcta,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zctp,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zpoc,
      ZrespAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zngas,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zdcoc,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zrom,
      ZmuscAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zpoh,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zaohwnoasam,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zca,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zaba,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zfa,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zpp,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zeoeav,
      ZcardioAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zappa,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zaoo,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zijai,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zmi,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZpsyAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zaswnm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Znoh,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zeolas,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zeoaparistpohrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zossfobtwi,
      ZgasAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zcni,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Znosd,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zdtris,
      ZneuroAbnrm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zruol,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZEndo_VH', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zntat,
      ZskinAbnrm,
      ZproDia,
      ZtreatInvPln,
      ZtreatMlt,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zhosp_required_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ZtreatHosp,
      ZtreatExtmLen,
      @Semantics.largeObject:{ mimeType: 'EndMimetype', fileName: 'EndFilename',

      contentDispositionPreference: #INLINE }
      End_Attachment,
      @Semantics.mimeType: true
      EndMimetype,
      EndFilename,
      Remarks,
      Ifother,
      @Semantics.businessDate.at: true
      Followdate,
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
      _med : redirected to composition child ZOPD_C_ENDOCRN_MED
}
