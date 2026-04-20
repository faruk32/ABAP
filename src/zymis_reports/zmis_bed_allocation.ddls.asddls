@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bed Allocation Status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true

define view entity ZMIS_BED_ALLOCATION
  as select distinct from ZHIMS_I_IPD_ADM
  association [*] to ZHIMS_I_PATIENT_REG as _reg  on  $projection.patient_id = _reg.customerid
  association [*] to YVH_MARGE_PACKAGE   as _pack on  $projection.patient_id = _pack.patientId
                                                  and $projection.adm_id     = _pack.admid
{
  key patient_id,
  key adm_id,
  key _pack.packname                                                               as admpack,
      @Consumption.valueHelpDefinition: [
      { entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
      _reg.zloc_detl,
      full_name,
      adm_date,
      adm_status,
      kp_fname,
      kp_mname,
      kp_lname,
      concat_with_space( concat_with_space(kp_fname, kp_mname, 1), kp_lname, 1)    as concatenated_kpname,
      kp_phone,
      kp2_fname,
      kp2_mname,
      kp2_lname,
      concat_with_space( concat_with_space(kp2_fname, kp2_mname, 1), kp2_lname, 1) as concatenated_kp2name,
      kp2_phone,
      _reg.concatenated_add,
      _reg.zcity,
      //  ext_ref_doc,
      //  int_ref_doc,
      cast( case when ext_ref_doc is not initial and int_ref_doc is initial
        then ext_ref_doc
        when ext_ref_doc is initial and int_ref_doc is not initial
        then int_ref_doc
        else ''
        end as zext_doctor preserving type )                                       as ref_doc,
      //Changed by Anannya 23-02-2025
      cast( case when adm_under is not initial and adm_under2 is initial and adm_under3 is initial
                  then  adm_under
                when adm_under2 is not initial and adm_under is not initial and adm_under3 is initial
                   then concat (adm_under,concat(',',adm_under2))
                when adm_under3 is not initial and adm_under2 is not initial and adm_under is not initial
                then concat(adm_under,concat(',', concat(adm_under2, concat(',',adm_under3))))

                else ''
          end  as abap.char( 200 ) )                                               as concatenated_doctor,
      alloc_bed,
      //      @UI.hidden: true
      payer,
      payeruhid,
      //  payerid,
      tpa,

      @Semantics.amount.currencyCode: 'cuky'
      _pack.packRate                                                               as packamount,
      _pack.cuky,
      _reg,
      _pack

}
