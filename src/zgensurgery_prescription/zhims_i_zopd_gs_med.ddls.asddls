@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for OPD Doctor Medicine'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zhims_i_zopd_GS_med
  as select from zgs_pres_med
  association to parent zhims_i_zgensurgery_pres as _presc on  $projection.OpdBill = _presc.OpdBill
                                                           and $projection.Zuid    = _presc.Zuid
{
  key zuid            as Zuid,
  key opd_bill        as OpdBill,
  key slno            as Slno,
      medcinname      as Medcinname,
      productstatus   as Productstatus,
      route           as Route,
      dosage          as Dosage,
      value           as Value,
      duration        as Duration,
      zwhen           as Zwhen,
      note            as Note,
      zcreatedby      as Zcreatedby,
      zcreatedat      as Zcreatedat,
      zchngdby        as Zchngdby,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged,
      _presc
}
