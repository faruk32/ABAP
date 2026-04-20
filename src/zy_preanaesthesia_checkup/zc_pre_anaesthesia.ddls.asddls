@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pre Anaesthesia Check Up Main Root CDS'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true   

define root view entity ZC_PRE_ANAESTHESIA
  provider contract transactional_query
  as projection on ZI_PRE_ANAESTHESIA
{
  key Zuuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ADM_INFO_V2', element: 'AdmId' },useForValidation: true}]
      @EndUserText.label: 'Admission Id'
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true  
  key AdmId,
      PatientName,
      Age,
      Sex,
      Uhid,
      Entrydate,
      Entrytime,
      Diagnosis,
      PropOperation,
      BpCrt,
      Hr,
      Weight,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PHYSTAT', element: 'value_low' },useForValidation: true}]
      PhyStat,
      Hgb,
      Glucose,
      Protein,
      Hiv,
      Xray,
      Pcv,
      Urea,
      Alb,
      HbsAg,
      Ecg,
      Wbc,
      Creat,
      TotalBill,
      Hcv,
      Echo,
      Plate,
      Na,
      DirBill,
      BloodGroup,
      Stress,
      Pt,
      K,
      Ldh,
      T3,
      Other,
      Ptt,
      Ca,
      AlkPhos,
      T4,
      Inr,
      Mg,
      Amylase,
      Tsh,
      Cl,
      Sgot,
      Allergies,
      Cvs,
      Resp,
      Diabetes,
      MedCns,
      Renal,
      Hepatic,
      PhyActivity,
      MedOthers,
      PastAnaesthetic,
      Airway,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PHYMP', element: 'value_low' },useForValidation: true}]
      Mp,
      MouthOpening,
      Mentohyoid,
      Neck,
      Teeth,
      Lungs,
      Heart,
      PhyexamCns,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNONA', element: 'value_low' },useForValidation: true}]
      Pregnant,
      Venous,
      SpineExam,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ANPLAN', element: 'value_low' },useForValidation: true}]
      AnaestheticPlan,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_YESNO', element: 'value_low' },useForValidation: true}]
      PeriOp,
      Dvt,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_INFORMED_CONS', element: 'value_low' },useForValidation: true}]
      InformedConsent,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_POST_OP', element: 'value_low' },useForValidation: true}]
      PostOp,
      OtherInstr,
      Signature,
      Name,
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
      _drugs : redirected to composition child ZC_PRE_ANAE_DRUGS
}
