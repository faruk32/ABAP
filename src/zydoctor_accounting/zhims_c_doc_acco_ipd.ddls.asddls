@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for ZDOC_ACCO_IPD'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_DOC_ACCO_IPD
  provider contract transactional_query
  as projection on ZHIMS_I_DOC_ACCO_IPD
{
  key zuid,
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_EXT_HOS_DOC', element: 'DoctorId'},
            additionalBinding: [

        { localElement: 'docname', element: 'DoctorName', usage: #RESULT }
            ],useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key Doctorid,
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZI_PAYER_RATE_HD', element: 'payer'},
             additionalBinding: [{ localElement: 'Payer', element: 'name' , usage: #FILTER_AND_RESULT },
             { localElement: 'payerid', element: 'Payerid' , usage: #RESULT }
              ], useForValidation: true}]
  key Payercat,
      @EndUserText.label: 'Payer UHID'
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'uhid' },
      additionalBinding: [{ localElement: 'Payercat', element: 'payer' , usage: #FILTER_AND_RESULT },
      { localElement: 'Payer', element: 'name' , usage: #RESULT }
      ], useForValidation: true
      }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}

  key Payerid,
      Payer,
      Docname,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_ROLE_PLAY', entity.element: 'text' , useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      Role,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ADM_STATUS', element: 'value_low' },useForValidation: true,distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Typecase,
      GeneralPer,
      Cardiology,
      Hematologist,
      Padeatrict,
      Radiation,
      Brachy,
      @Semantics.currencyCode: true
      CukyField,
      Chemo,
      //      PetChrgPat,
      radiation_fix,
      Kidneybio,
      Retuximab,
      //      Bladdercl,
      all_pack,
      Nephrouro,
      Cag,
      Cbg,
      PtcaSs,
      PtcaDs,
      PtcaTs,
      PpmDddr,
      DcMriIcd,
      CrtPMri,
      CrtDMri,
      Reference,
      ReferalFixRate,
      Pshysiotherapy,
      //      ChargesToPat,
      open_ot,
      @Semantics.amount.currencyCode: 'CukyField'
      puv_fulguration,
      @Semantics.amount.currencyCode: 'CukyField'
      pyeloplastyopen,
      @Semantics.amount.currencyCode: 'CukyField'
      pyeloplastylap,
      @Semantics.amount.currencyCode: 'CukyField'
      pd_cath_inj,
      @Semantics.amount.currencyCode: 'CukyField'
      phimisis_gr_a,
      @Semantics.amount.currencyCode: 'CukyField'
      hernia_gr_b,
      @Semantics.amount.currencyCode: 'CukyField'
      hernia_gr_c,
      @Semantics.amount.currencyCode: 'CukyField'
      udt_uni_open,
      @Semantics.amount.currencyCode: 'CukyField'
      udt_bil_open,
      @Semantics.amount.currencyCode: 'CukyField'
      overidop_gr_d,
      @Semantics.amount.currencyCode: 'CukyField'
      appendix_gr_c,
      @Semantics.amount.currencyCode: 'CukyField'
      cholecyst_gr_c,
      Zcreatedby,
      Zcreatedat,
      Zchangedby,
      Zlcllastchanged,
      Zlastchanged

}
