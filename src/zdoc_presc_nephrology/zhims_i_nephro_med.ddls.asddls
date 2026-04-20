@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for Nephrology Medicine'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_NEPHRO_MED
  as select from zpresc_neph_med
  association to parent ZHIMS_I_PRESC_NEPHRO as _parent on  $projection.OpdBill = _parent.OpdBill
                                                        and $projection.Zuid    = _parent.Zuid
{
  key zuid            as Zuid,
  key opd_bill        as OpdBill,
  key slno            as Slno,
      predata,
      medcinname      as Medcinname,
      productstatus,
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
      _parent
}
