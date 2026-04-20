@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Daily Nursing'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZDLY_C_NURSING
  provider contract transactional_query
  as projection on ZDLY_I_NURSING
{
  key Zuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_PAT', element: 'PatientId' },useForValidation: true}]
      @Search.defaultSearchElement: true
      @Search.textIndex: {
          required: true
      }
      @UI.selectionField: [{ position: 10 }]
      @EndUserText.label: 'UHID No.'
  key Patientid,
      @EndUserText.label: 'Patient Name'
      Patientname,
      @EndUserText.label: 'Age'
      Age,
      @EndUserText.label: 'Sex'
      Gender,
      @EndUserText.label: 'Date'
      EntryDate,
      @EndUserText.label: 'Time'
      EntryTime,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_EMOTIONAL_STATE', element: 'text' }, distinctValues: true}]
      EmStateM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_EMOTIONAL_STATE', element: 'text' }, distinctValues: true}]
      EmStateE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_EMOTIONAL_STATE', element: 'text' }, distinctValues: true}]
      EmStateN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_LEVEL_CONSCIOUS', element: 'text' }, distinctValues: true}]
      LevelM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_LEVEL_CONSCIOUS', element: 'text' }, distinctValues: true}]
      LevelE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_LEVEL_CONSCIOUS', element: 'text' }, distinctValues: true}]
      LevelN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      OrientM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      OrientE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      OrientN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_SPEECH', element: 'text' }, distinctValues: true}]
      SpeechM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_SPEECH', element: 'text' }, distinctValues: true}]
      SpeechE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_SPEECH', element: 'text' }, distinctValues: true}]
      SpeechN,
      LimbM,
      LimbE,
      LimbN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_CHEST_MOVEMENT', element: 'text' }, distinctValues: true}]
      ChestM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_CHEST_MOVEMENT', element: 'text' }, distinctValues: true}]
      ChestE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_CHEST_MOVEMENT', element: 'text' }, distinctValues: true}]
      ChestN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_RESPIRATORY', element: 'text' }, distinctValues: true}]
      RespiratoryM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_RESPIRATORY', element: 'text' }, distinctValues: true}]
      RespiratoryE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_RESPIRATORY', element: 'text' }, distinctValues: true}]
      RespiratoryN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      CoughM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      CoughE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      CoughN,
      OxygenM,
      OxygenE,
      OxygenN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_CHEST_DRAINS', element: 'text' }, distinctValues: true}]
      ChestdrainM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_CHEST_DRAINS', element: 'text' }, distinctValues: true}]
      ChestdrainE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_CHEST_DRAINS', element: 'text' }, distinctValues: true}]
      ChestdrainN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_CARDIOVASCULAR', element: 'text' }, distinctValues: true}]
      CardioM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_CARDIOVASCULAR', element: 'text' }, distinctValues: true}]
      CardioE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_CARDIOVASCULAR', element: 'text' }, distinctValues: true}]
      CardioN,
      BpM,
      BpE,
      BpN,
      PulseM,
      PulseE,
      PulseN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_PACEMAKER', element: 'text' }, distinctValues: true}]
      PacemekerM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_PACEMAKER', element: 'text' }, distinctValues: true}]
      PacemekerE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_PACEMAKER', element: 'text' }, distinctValues: true}]
      PacemekerN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_MOUTH', element: 'text' }, distinctValues: true}]
      MouthM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_MOUTH', element: 'text' }, distinctValues: true}]
      MouthE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_MOUTH', element: 'text' }, distinctValues: true}]
      MouthN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_TEETH', element: 'text' }, distinctValues: true}]
      TeethM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_TEETH', element: 'text' }, distinctValues: true}]
      TeethE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_TEETH', element: 'text' }, distinctValues: true}]
      TeethN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_TONGUE', element: 'text' }, distinctValues: true}]
      TongueM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_TONGUE', element: 'text' }, distinctValues: true}]
      TongueE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_TONGUE', element: 'text' }, distinctValues: true}]
      TongueN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      OralM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      OralE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      OralN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      AbdomonalM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      AbdomonalE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      AbdomonalN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      NauseaM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      NauseaE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      NauseaN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      VomitingM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      VomitingE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      VomitingN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      NbmM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      NbmE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      NbmN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_NUTRITION_ROUTE', element: 'text' }, distinctValues: true}]
      NutritionM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_NUTRITION_ROUTE', element: 'text' }, distinctValues: true}]
      NutritionE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_NUTRITION_ROUTE', element: 'text' }, distinctValues: true}]
      NutritionN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      BowelM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      BowelE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      BowelN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      ConstiM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      ConstiE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      ConstiN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      DiarrhM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      DiarrhE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      DiarrhN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      MelenaM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      MelenaE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      MelenaN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_GENITOUR', element: 'text' }, distinctValues: true}]
      GenitourM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_GENITOUR', element: 'text' }, distinctValues: true}]
      GenitourE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_GENITOUR', element: 'text' }, distinctValues: true}]
      GenitourN,
      UrcolM,
      UrcolE,
      UrcolN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      SedimentM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      SedimentE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      SedimentN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      HematM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      HematE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      HematN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_GENITORETE', element: 'text' }, distinctValues: true}]
      GenitoreteM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_GENITORETE', element: 'text' }, distinctValues: true}]
      GenitoreteE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_GENITORETE', element: 'text' }, distinctValues: true}]
      GenitoreteN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_SKIN', element: 'text' }, distinctValues: true}]
      IntegumentaryM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_SKIN', element: 'text' }, distinctValues: true}]
      IntegumentaryE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_SKIN', element: 'text' }, distinctValues: true}]
      IntegumentaryN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_CYANOSIS', element: 'text' }, distinctValues: true}]
      CyanosisM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_CYANOSIS', element: 'text' }, distinctValues: true}]
      CyanosisE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_CYANOSIS', element: 'text' }, distinctValues: true}]
      CyanosisN,
      OedemaM,
      OedemaE,
      OedemaN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      IcterusM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      IcterusE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      IcterusN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_TEMPERATURE', element: 'text' }, distinctValues: true}]
      TemperatureM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_TEMPERATURE', element: 'text' }, distinctValues: true}]
      TemperatureE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_TEMPERATURE', element: 'text' }, distinctValues: true}]
      TemperatureN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_EYES_NOSE', element: 'text' }, distinctValues: true}]
      EyesNoseM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_EYES_NOSE', element: 'text' }, distinctValues: true}]
      EyesNoseE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_EYES_NOSE', element: 'text' }, distinctValues: true}]
      EyesNoseN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_SLEEP', element: 'text' }, distinctValues: true}]
      SleepM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_SLEEP', element: 'text' }, distinctValues: true}]
      SleepE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_SLEEP', element: 'text' }, distinctValues: true}]
      SleepN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_FALL_RISK', element: 'text' }, distinctValues: true}]
      FallRiskM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_FALL_RISK', element: 'text' }, distinctValues: true}]
      FallRiskE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVHLP_FALL_RISK', element: 'text' }, distinctValues: true}]
      FallRiskN,
      CentralSiteM,
      CentralSiteE,
      CentralSiteN,
      CentralCondM,
      CentralCondE,
      CentralCondN,
      PeripheralSiteM,
      PeripheralSiteE,
      PeripheralSiteN,
      PeripheralCondM,
      PeripheralCondE,
      PeripheralCondN,
      ArterialSiteM,
      ArterialSiteE,
      ArterialSiteN,
      ArterialCondM,
      ArterialCondE,
      ArterialCondN,
      AnyOtherSiteM,
      AnyOtherSiteE,
      AnyOtherSiteN,
      AnyOtherCondM,
      AnyOtherCondE,
      AnyOtherCondN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      IncisionalM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      IncisionalE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      IncisionalN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      HealthyM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      HealthyE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      HealthyN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      OozingM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      OozingE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      OozingN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      DressingM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      DressingE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      DressingN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      BleedingM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      BleedingE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      BleedingN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      VagDischargeM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      VagDischargeE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      VagDischargeN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      HeightM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      HeightE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      HeightN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      FetalMovM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      FetalMovE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      FetalMovN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      FhsM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      FhsE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      FhsN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      DribblingM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      DribblingE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      DribblingN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      AbPainM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      AbPainE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      AbPainN,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      ContractionM,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      ContractionE,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      ContractionN,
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
