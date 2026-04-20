@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View of ZHIMS_I_ZOPD_ONCOLOGY'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_ZOPD_ONCOLOGY
  provider contract transactional_query
  as projection on ZHIMS_I_ZOPD_ONCOLOGY
{
  key Zuuid,
      //      @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_opd_bill', element: 'OPDBILL' },
      //                  useForValidation: true
      //                                      }]
      //      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_BILL', element: 'OPDBILL' },
                  additionalBinding: [{ localElement: 'Patientid', element: 'PATIENTID' , usage: #RESULT },
                                      { localElement: 'Patientname', element: 'PATIENTNAME' , usage: #RESULT },
                                      { localElement: 'Gender', element: 'GENDER' , usage: #RESULT },
                                      { localElement: 'Age', element: 'Age' , usage: #RESULT },
                                      { localElement: 'AgeUnit', element: 'Age_unit' , usage: #RESULT },
                                      { localElement: 'Payername', element: 'PAYERNAME' , usage: #RESULT } ]}]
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
      @UI.multiLineText: true
      Pamedhist,
      @UI.multiLineText: true
      Famiyhist,
      @UI.multiLineText: true
      Socialhist,
      Currmed,
      Phybp,
      Phytemp,
      Phyres,
      Phypulse,
      Phyreh,
      Phychar,
      phynote,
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
      Genappear,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Consrec,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Consgen,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Consobes,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Consema,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Consconv,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Consdefo,
      Consab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Eyespink,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Eyesptos,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Eyesjaun,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Eyesper,
      Eyesoth,
      Eyesab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Thorlip,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Thororal,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Thorsali,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Thorphar,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Thorbleed,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Thorswel,
      Thorab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Respeffort,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Respausult,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Respperc,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Respchest,
      Respab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Gentogenit,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Genitpros,
      Genitab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Necktend,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Neckmass,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Necktrach,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Neckthyro,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Necknodules,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Necktenderness,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Neckmov,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Neckbruits,
      Neckab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Abdodist,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Abdosoft,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Abdomass,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Abdotend,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Abdobowel,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Abdoorgan,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Abdohern,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Abdopr,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Abdohaem,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Abdospasm,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Abdofissu,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Abdofist,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Abdogrow,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Abdoprtender,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Andoblood,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Abdomucous,
      Abdoab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Lympneck,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Lympaxill,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Lympgroin,
      Lympab,
      Lympoth,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Cardpedal,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Cardcarot,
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
      Neurcons,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Neurabnorgas,
      Neurab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Muscabnorg,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Muscdigital,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Muscwast,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Muscdefo,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Musclimit,
      Muscab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Skininsp,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Skinulcers,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Skinswel,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Skinnail,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Skinvari,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Skinwound,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Skinpalpa,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Skinindur,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Skinsubc,
      Skinab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Psycorien,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Psycappro,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Psycintact,
      Psycab,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Breasinsp,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Breassymm,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Breasskin,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Breasnipple,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Breaspalp,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Breaslump,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Breastender,
      Breasab,
      Provdia,
      Invstpl,
      @UI.hidden: true
      Maintreat,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Hosreq,
      Hosest,
      Zdate,
      Ztime,
      followdate,
      allergy,
      remarks,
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
      _med : redirected to composition child ZHIMS_C_ZOPD_ONCOLOGY_MEDC
}
