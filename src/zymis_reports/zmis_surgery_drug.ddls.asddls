@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS for Surgery Drug'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
@Metadata.allowExtensions: true
define view entity ZMIS_SURGERY_DRUG
  as select from zipd_surg_drug_i    as _drug
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = _drug.patientid
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb           = $session.user
                                                and(
                                                  (
                                                    uloc.Location         = pat_reg.zloc_detl
                                                  )
                                                  or(
                                                    uloc.Location         = ''
                                                    and pat_reg.zloc_detl = 'KOLKATA'
                                                    or pat_reg.zloc_detl  = 'SILIGURI'
                                                  )
                                                )

  association [*] to zipd_adm as _adm on  $projection.patientid = _adm.patient_id
                                      and $projection.admid     = _adm.adm_id
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key _drug.admid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key _drug.patientid,
  key _drug.itemno,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key _drug.sydate,
      _drug.material,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      _drug.drug,
      @Consumption.valueHelpDefinition: [
          { entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}
          ]
      pat_reg.zloc_detl,
      _drug.batch,
      _drug.expdate,
      _drug.cuky_field,
      @Semantics.amount.currencyCode :'Cuky_Field'
      _drug.rate,
      _drug.unit_field,
      @Semantics.quantity.unitOfMeasure :'Unit_Field'
      _drug.quan,
      //      @Semantics.amount.currencyCode :'Cuky_Field'
      ( cast( _drug.rate as int4) * cast( _drug.quan as int4 ) ) as amount,
      //      cancel_rsn,
      //      remarks,
      _drug.cancel,
      //      candt,
      //      cancelby,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      _adm.full_name,
      _adm.adm_under,
      _adm
      //      zcreatedat,
      //      zchngdby,
      //      zlcllastchanged,
      //      zlastchanged
}
where
  _drug.cancel != 'CANCEL'
