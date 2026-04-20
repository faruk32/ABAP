@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZHIMS_I_ZOPD_UROLOGY'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_ZOPD_UROLOGY
  provider contract transactional_query
  as projection on ZHIMS_I_ZOPD_UROLOGY
{
  key Zuuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_opd_bill', element: 'OPDBILL' },
              useForValidation: true
                                  }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key Opdbill,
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
      Chiefcomp,
      Histprill,
      Allergy,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Painscrn,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_PAINSCORE', element: 'value_low'},
      distinctValues: true, useForValidation: true
      }]
      Painscore,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Painmanage,
      Pamedhist,
      Famiyhist,
      Socialhist,
      Currmed,
      Phybp,
      Phytemp,
      Phyres,
      Phypulse,
      Phyreh,
      Phychar,
      Phynote,
      Genappear,
      Develophis,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_NUTRITION', element: 'value_low'},
        distinctValues: true
        }]
      Nutition,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_PROGNOSIS', element: 'value_low'},
        distinctValues: true
        }]
      Prognosis,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Necktender,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Neckthryom,
      Neckab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Cardrr,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Cardperi,
      Cardab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Skinras,
      Skinab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Lymneck,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Lymaxill,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Lymgroin,
      Lymab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Respnorm,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Respclear,
      Respab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Neuroapp,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Neuroox3,
      Neuroab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Genanus,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Genrashs,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Genepid,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Gentest,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Genureth,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Genpenli,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Genprost,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Genrenal,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Genrect,
      Genab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Gasabdo,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Gashepat,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Gashern,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Gasguia,
      Gasab,
      Othcomm,
      Provdia,
      Invstpl,
      Maintreat,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Hosreq,
      Hosest,
      Remarks,
      Followdt,
      Zdate,
      Ztime,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',

            contentDispositionPreference: #INLINE }
      Attachment,
      @Semantics.mimeType: true
      Mimetype,
      Filename,
      @Semantics.user.createdBy: true
      Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
      @Semantics.user.lastChangedBy: true
      Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged,
      _child : redirected to composition child ZHIMS_C_ZOPD_UROLOGY_MED
}
