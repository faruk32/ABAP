@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Base View: Oncology Prescription Doc Medicine - Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_ZOPD_ONCOLOGY_MEDC
  as select from zoncology_medc
  association to parent ZHIMS_I_ZOPD_ONCOLOGY as _presc on  $projection.OpdBill = _presc.Opdbill
                                                        and $projection.Zuid    = _presc.Zuuid

{
  key zuid            as Zuid,
  key opd_bill        as OpdBill,
  key slno            as Slno,
      fetchm,
      medcinname      as Medcinname,
      productstatus,
      route           as Route,
      dosage          as Dosage,
      value           as Value,
      duration        as Duration,
      zwhen           as Zwhen,
      note            as Note,
      @Semantics.user.createdBy: true
      zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat      as Zcreatedat,
      @Semantics.user.localInstanceLastChangedBy: true
      zchngdby        as zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged,
      _presc
}
