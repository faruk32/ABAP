@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZNEONATOLOGY_P'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_OPD_ZNEONATOLOGY_P
  provider contract transactional_query as projection on ZHIMS_I_OPD_ZNEONATOLOGY_P
{
  key Zuid,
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
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_INFORMANT', element: 'value_low'},
        distinctValues: true
        }]
      Imforment,
      Chiefcomp,
      Histprill,
      Feedhist,
      Immuhist,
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
      Phyhr,
      Phybp,
      Phytemp,
      Phyres,
      Phyleng,
      Phyweight,
      Phyhc,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Conpallor,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Conlcter,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Condysm,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Connutri,
      Conabf,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Eyeredness,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Eyereflex,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Eyepupi,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Eyesqi,
      Eyeabf,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Thronose,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Throears,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Throorph,
      Throabf,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Respeff,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Respauscult,
      @UI.hidden: true
      Respoth,
      Respabf,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Headcep,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Headcran,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Headsize,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Headshape,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Headfaci,
      Headabf,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Dysmminor,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Dysmmajor,
      Dysmabf,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Gasabd,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Gashern,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Gasliver,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Gasbowel,
      Gasabf,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Cardweight,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Cardbreath,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Cardcyan,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Cardpuls,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Cardheart,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Cardmur,
      Cardabf,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Neuant,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Neutone,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Neureflex,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Neuneuro,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Neudev,
      Neuabf,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Psyappr,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Psyexc,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Psyint,
      Psyabf,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Skturg,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Skrash,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Skhem,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Skneur,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Skpigm,
      Skoth,
      Skabf,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Genmass,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Gengenti,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Gentest,
      Genabf,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Endmass,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Endskin,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Endcoar,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Endpen,
      Endabf,
      Others,
      Provdia,
      Invstpl,
      Maintreat,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'YVH_DOC_PRES_CHECK', element: 'value_low'},
            distinctValues: true, useForValidation: true
            }]
      Hosreq,
      Hosest,
      @UI.hidden: true
      Investigation,
      Allergy,
      Remarks,
      Fdate,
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
      _med : redirected to composition child ZHIMS_C_NEON_MED
}
