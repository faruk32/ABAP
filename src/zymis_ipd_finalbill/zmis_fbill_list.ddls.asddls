@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Final bill list details'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ]  } */
define view entity ZMIS_FBILL_LIST
  //  as select from zipd_adm// For Siliguri Rollout Changes on 30.10.2025
  as select from ZHIMS_I_IPD_ADM
  association [1] to zipd_fbill_hdr        as _fbill   on  $projection.patient_id = _fbill.patient_id
                                                       and $projection.adm_id     = _fbill.adm_id
  association [*] to ZHIMS_I_IPD_DISCHARGE as _disch   on  $projection.patient_id = _disch.Zpatientid
                                                       and $projection.adm_id     = _disch.Zadmissionid
  association [*] to ZI_PAYER              as _offcode on  $projection.ofc_code = _offcode.offcode
{
  key patient_id,
  key adm_id,
  key _fbill.ipd_bill,
      _fbill.status,
      @Consumption.valueHelpDefinition: [{ entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      @UI.selectionField: [{ position: 100 }]
      @EndUserText.label: 'Location'
      zloc_detl,
      full_name,
      adm_date,
      chgbl_bed_typ,
      _disch.Zdate as Disdate,
      _disch.Zdischargedesc,
      payer,
      payeruhid,
      daycare,
      ins_com,
      _fbill.tparefno,
      ofc_code,
      _offcode.area,
      _offcode.desig,
      _offcode.yadd,
      _fbill,
      _disch,
      _offcode
}
where
  _fbill.status = 'FINAL'
