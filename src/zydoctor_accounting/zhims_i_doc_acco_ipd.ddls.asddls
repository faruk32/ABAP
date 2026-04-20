@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZHIMS_I_DOC_ACCO_IPD
  as select from zdoc_acco_ipd
{
  key zuid             as zuid,
  key doctorid         as Doctorid,
  key payercat         as Payercat,
  key payerid          as Payerid,
      payer            as Payer,
      docname          as Docname,
      role             as Role,
      typecase         as Typecase,
      general_per      as GeneralPer,
      cardiology       as Cardiology,
      hematologist     as Hematologist,
      padeatrict       as Padeatrict,
      radiation        as Radiation,
      brachy           as Brachy,
      @Consumption.valueHelpDefinition: [ {
        entity.name: 'I_CurrencyStdVH',
        entity.element: 'Currency',
        useForValidation: true
      } ]
      cuky_field       as CukyField,
      @Semantics.amount.currencyCode: 'CukyField'
      chemo            as Chemo,
      @Semantics.amount.currencyCode: 'CukyField'
      //      pet_chrg_pat     as PetChrgPat,
      radiation_fix,
      @Semantics.amount.currencyCode: 'CukyField'
      kidneybio        as Kidneybio,
      @Semantics.amount.currencyCode: 'CukyField'
      retuximab        as Retuximab,
      @Semantics.amount.currencyCode: 'CukyField'
      //      bladdercl        as Bladdercl,
      open_ot,
      @Semantics.amount.currencyCode: 'CukyField'
      nephrouro        as Nephrouro,
      @Semantics.amount.currencyCode: 'CukyField'
      cag              as Cag,
      @Semantics.amount.currencyCode: 'CukyField'
      cbg              as Cbg,
      @Semantics.amount.currencyCode: 'CukyField'
      ptca_ss          as PtcaSs,
      @Semantics.amount.currencyCode: 'CukyField'
      ptca_ds          as PtcaDs,
      @Semantics.amount.currencyCode: 'CukyField'
      ptca_ts          as PtcaTs,
      @Semantics.amount.currencyCode: 'CukyField'
      ppm_dddr         as PpmDddr,
      @Semantics.amount.currencyCode: 'CukyField'
      dc_mri_icd       as DcMriIcd,
      @Semantics.amount.currencyCode: 'CukyField'
      crt_p_mri        as CrtPMri,
      @Semantics.amount.currencyCode: 'CukyField'
      crt_d_mri        as CrtDMri,
      reference        as Reference,
      @Semantics.amount.currencyCode: 'CukyField'
      referal_fix_rate as ReferalFixRate,
      @Semantics.amount.currencyCode: 'CukyField'
      pshysiotherapy   as Pshysiotherapy,
      @Semantics.amount.currencyCode: 'CukyField'
      //      charges_to_pat   as ChargesToPat,
      all_pack,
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
      @Semantics.user.createdBy: true
      zcreatedby       as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat       as Zcreatedat,
      @Semantics.user.localInstanceLastChangedBy: true
      zchangedby       as Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged  as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged     as Zlastchanged

}
