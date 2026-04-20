@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bed Status Occupancy API'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_BED_STATUS
  as select from ZHIMS_I_BED_PAT_CURR as _Pat
  association [0..1] to ZHIMS_PATIENT_DETAILS as _Reg on  _Reg.customerid =  _Pat.patient_id
                                                   and _Pat.patient_id is not null
                                                   and _Pat.patient_id <> ''

{

  key bedid,
      BEDTYPE,
      floor,
      location,
      WARDNO,
      Availability,
      patient_id,
      adm_id,
      adm_under,
      _Reg.zpatient_id       as reg_id,
      _Reg.concatenated_name as name,
      _Reg.zage              as age,
      _Reg.zgender           as gender

}
