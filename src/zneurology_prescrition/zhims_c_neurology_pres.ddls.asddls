@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View  ZHIMS_I_NEUROLOGY_PRES'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_NEUROLOGY_PRES
  provider contract transactional_query
  as projection on ZHIMS_I_NEUROLOGY_PRES
{
  key Zuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },
            additionalBinding: [{ localElement: 'Patientid', element: 'PATIENTID' , usage: #RESULT },
                                { localElement: 'Patientname', element: 'PATIENTNAME' , usage: #RESULT },
                                { localElement: 'Gender', element: 'GENDER' , usage: #RESULT },
                                { localElement: 'Age', element: 'Age' , usage: #RESULT },
                                { localElement: 'AgeUnit', element: 'Age_unit' , usage: #RESULT },
                                { localElement: 'Payername', element: 'PAYERNAME' , usage: #RESULT } ]},{useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key OpdBill,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      prevdata,
      Payerhuid,
      Patientname,
      Payername,
      Gender,
      Age,
      AgeUnit,
      Patientid,
      Opddate,
      Doctorname,
      Doctorid,
      ChiefComp,
      HistPrestIllness,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'zvh_checkbox', element: 'value_low'},
            distinctValues: true
            },{useForValidation: true}]
      Painscreening,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAINSCORE', element: 'value_low'},
      distinctValues: true
      },{useForValidation: true}]
      Painscore,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      Painmanage,
      zdate,
      ztime,
      MedHist,
      FamHist,
      SocHist,
      CurrMed,
      PhyHr,
      PhyBp,
      PhyResp,
      PhySpo2,
      PhyHeight,
      PhyWeight,
      PhyTemp,
      phy_note,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_NUTRITION', element: 'value_low'},
        distinctValues: true
        }]
      nutrition,
      development,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_PROGNOSIS', element: 'value_low'},
        distinctValues: true
        }]
      prognosis,
      Appearance,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      RespEff,
      RespEffAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      RespAus,
      RespAusAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      RespPer,
      RespPerAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      CardPulse,
      CardPulseAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      CardRrr,
      CardRrrAb,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      card_peri,
      card_peri_ab,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      EyeOpth,
      EyeOpthAb,
      OtherFind,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_RIGHT_LEFT', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      NeexHand,
      NeexMental,
      NeexGcs,
      NeexEo,
      NeexBvr,
      NeexBmr,
      NeexHead,
      NeexSpeech,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_CRANIAL_NERVE', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      NeexCraText,
      NeexCraValue,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_MOTOR_SYSTEM', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      NeexMotor,
      NeexInvmov,
      neex_sensor,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_RIGHT_LEFT', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      NeexRefdBicep,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_RIGHT_LEFT', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      NeexRefdSupina,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_RIGHT_LEFT', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      NeexRefdTricep,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_RIGHT_LEFT', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      NeexRefdKnee,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_RIGHT_LEFT', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      NeexRefdAnkle,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_RIGHT_LEFT', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      NeexRefdClouns,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_RIGHT_LEFT', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      NeexRefsPlant,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_RIGHT_LEFT', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      NeexRefsAbdom,
      NeexRefpath,
      NeexCoord,
      NeexSpine,
      NeexGait,
      NeexPerAns,
      NeexMeniIrr,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      MusGait,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      MusStrength,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        },{useForValidation: true}]
      MusTone,
      Diagnosis,
      Investigation,
      MedAdvice,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           },{useForValidation: true}]

      Hospitalization,
      Elos,
      Remarks,
      Allergy,
      Others,
      Fdate,
      @Semantics.largeObject:{ mimeType: 'Mimetype', fileName: 'Filename',
         contentDispositionPreference: #INLINE }
      Attachment,
      @Semantics.mimeType: true
      Mimetype,
      Filename,
      Zcreatedby,
      Zcreatedat,
      Zchngdby,
      Zlcllastchanged,
      Zlastchanged,
      _med : redirected to composition child ZHIMS_C_NEUROL_MED

}
