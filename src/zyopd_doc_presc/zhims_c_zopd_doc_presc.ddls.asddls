@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for OPD Doctor Presc'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_ZOPD_DOC_PRESC
  provider contract transactional_query
  as projection on ZHIMS_I_ZOPD_DOC_PRESC
{

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_opd_doc_presc', element: 'Opdbill' }, 
      useForValidation: true                         
                          }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key Opdbill,
      Prescno,
      Patientname,
      Payername,
      Gender,
      Patientid,
      Opddate,
      Doctorname,
      doctorid,
      Bodytemp,
      Bodypres,
      Resprate,
      Height,
      Weight,
      Spo2,
      Pulse,
      Capbldgluco,
      Bmi,
      Headcircum,
      Bodysur,
      Cheifcompl,
      Pastmedhis,
      Gcs,
      Famsochis,
      Pastinves,
      Genexam,
      Allergihis,
      Premed,
      Loclexm,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      Pallor,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      Icterus,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      Oedema,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      Clubbing,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      Lymphedema,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_checkbox', element: 'value_low'},
        distinctValues: true
        }]
      Nutriscreen,
      Cns,
      Others,
      Obggynae,
      Diagnosis,
      Cvs,
      Perabdomen,
      Respiratory,
      Maternal,
      Consermang,
      Anyprosurgpro,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'zvh_proposal_admi', element: 'text'},
        distinctValues: true
        }]
      Proposaladm,
      Admdate,
      Remarks,
      Ifother,
      Followdate,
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
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged,
      /* Associations */
      _med : redirected to composition child ZHIMS_C_ZOPD_DOC_MEDC,
      _ser : redirected to composition child ZHIMS_C_ZOPD_DOC_SER
}
