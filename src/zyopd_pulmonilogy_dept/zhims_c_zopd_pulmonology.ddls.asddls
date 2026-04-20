@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection of ZHIMS_I_ZOPD_PULMONOLOGY'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_ZOPD_PULMONOLOGY
  provider contract transactional_query
  as projection on ZHIMS_I_ZOPD_PULMONOLOGY
{
  key Zuuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_opd_bill', element: 'OPDBILL' },
                  useForValidation: true
                                      }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key Opdbill,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      fetchm,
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
      phynote,
      //      @UI.hidden: true
      Genappear,
      develop_his,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_NUTRITION', element: 'value_low'},
        distinctValues: true
        }]
      nutition,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_PROGNOSIS', element: 'value_low'},
        distinctValues: true
        }]
      prognosis,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Thromuco,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      @UI.hidden: true
      Throturb,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Throteeth,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Throerythe,
      Throab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Necktrach,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      @UI.hidden: true
      Neckfrom,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Neckthyroid,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Neckveins,
      Neckab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Respeffort,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Resptend,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Resppercu,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Respauscult,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Respoexpan,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Respsounds,
      Respab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Gastroabdo,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Gastronohep,
      Gastroab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Cardauscult,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Cardexamin,
      Cardab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Extremdigital,
      @UI.hidden: true
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Extremfrom,
      Extremab,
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
      _child : redirected to composition child ZHIMS_C_ZOPD_PULNOMOLOGY_MED
}
