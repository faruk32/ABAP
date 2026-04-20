@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bed Allocation with Form Date To Date'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMIS_BED_ALLOCATION__C_API
  as select from ZMIS_BED_ALLOC_FINAL
  association [1] to ZHIMS_I_IPD_BED_ITEM as _item on  $projection.PatientId = _item.PatientId
                                                   and $projection.AdmId     = _item.AdmId
                                                   and $projection.slno      = _item.SlNo
{
  key PatientId,
  key AdmId,
  key slno,
      //    _item.Presentbedid,
      cast( case when _item.Changablebedid is not initial
                          then  _item.Changablebedid
                        when _item.Changablebedid is initial
                           then  _item.Presentbedid
                        else ''
                  end  as zbed_id preserving type)   as currentbed1,

      cast( case when _item.Changablebedid is not initial
                          then  _item.Changablebed
                        when _item.Changablebedid is initial
                           then  _item.Presentbed
                        else ''
                  end  as zbed_type preserving type) as currentbed1TYPE,
      _item.Changablebedid                           as currentbed,
      _item.Changablebed,
      _item.Fromdt                                   as FormDate,
      _item.Todt                                     as ToDate,
      _item.Efftime,
      _item
}
