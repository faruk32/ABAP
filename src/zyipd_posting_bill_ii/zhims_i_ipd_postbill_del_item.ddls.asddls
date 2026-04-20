@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for POSTING BILL DELETE ITEM'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_POSTBILL_DEL_ITEM
  as select from zpost_del_item
  association to parent ZHIMS_I_IPD_POSTBILL_HD as _HDR on  $projection.patient_id = _HDR.patient_id
                                                        and $projection.adm_id     = _HDR.adm_id
{
  key patient_id,
  key adm_id,
  key itemno,
      bill_type,
      mat_des,
      matnr,
      zcreatedby,
      zcreatedat,
      zchngdby,
      zlcllastchanged,
      zlastchanged,
      _HDR
}
