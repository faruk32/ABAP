@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for Dental Prescription'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define root view entity zhims_c_zdental_pres
  provider contract transactional_query
  as projection on zhims_i_zdental_pres
{
  key zuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_opd_bill', element: 'OPDBILL' },
              useForValidation: true
                                  }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key opd_bill,
       @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      predata,
      Patientname,
      Payername,
      Gender,
      Age,
      Ageunit,
      Patientid,
      Opddate,
      Doctorname,
      Doctorid,
      chiefcomp,
      histprestillness,
//      @Consumption.valueHelpDefinition: [{ entity:{
//      name: 'ZVH_PAINSCREENING', element: 'value_low'},
//      distinctValues: true
//      }]
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Painscreening,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAINSCORE', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      Painscore,
      @Consumption.valueHelpDefinition: [{ entity:{
       name: 'ZVH_PAINMANAGEMENT', element: 'value_low'},
       distinctValues: true, useForValidation: true
       }]
      Painmanage,
      medhist,
      famhist,
      sochist,
      currmed,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PRIMARYT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      El,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PRIMARYT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      Dl,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PRIMARYT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      Cl,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PRIMARYT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      Bl,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PRIMARYT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      Al,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PRIMARYT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      Ar,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PRIMARYT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      Br,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PRIMARYT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      Cr,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PRIMARYT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      Dr,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PRIMARYT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      Er,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERMANENTT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      L8,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERMANENTT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      L7,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERMANENTT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      L6,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERMANENTT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      L5,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERMANENTT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      L4,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERMANENTT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      L3,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERMANENTT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      L2,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERMANENTT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      L1,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERMANENTT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      R8,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERMANENTT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      R7,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERMANENTT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      R6,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERMANENTT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      R5,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERMANENTT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      R4,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERMANENTT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      R3,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERMANENTT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      R2,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERMANENTT', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      R1,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERIODONTALI', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      C16,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERIODONTALI', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      C11,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERIODONTALI', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      C26,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERIODONTALI', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      C46,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERIODONTALI', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      C31,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PERIODONTALI', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      C36,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_ORALHYGSTS', element: 'text'},
      distinctValues: true, useForValidation: true
      }]
      OralHygSts,
      StExamin,
      TmjExamin,
      EoExamin,
      FDiagnosis,
      Investigation,
      Treatment,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_HOSPITALIZATION', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      Hospitalization,
      Stay,
      remarks,
      allergy,
      others,
      fdate,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
      contentDispositionPreference: #INLINE }
      attachment,
      @Semantics.mimeType: true
      mimetype,
      filename,
      @Semantics.user.createdBy: true
      Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
      @Semantics.user.lastChangedBy: true
      Zchngdby,
      @Semantics.user.localInstanceLastChangedBy: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged,
      _nursing_p.capbldgluco,
      _nursing_p.pulse,
      _nursing_p.height,
      _nursing_p.bodysur,
      _nursing_p.bodytemp,
      _nursing_p.bmi,
      _nursing_p.weight,
      _nursing_p.spo2,
      _nursing_p.resprate,
      _nursing_p.bodypres,
      _nursing_p.headcircum,
      _opd.payer,
      _opd.patient_id,
      _opd.ext_doctor,
      _opd.int_doctor,
      _opd.vdate,
      _opd.zdate,
      _patient.zpatient_id,
      _patient.customerid,
      _patient.pat_name,
      _patient.zage,
      _patient.zdob,
      _patient.zage_unit,
      _patient.zgender,
      _med : redirected to composition child zhims_c_presc_dental_med
}
