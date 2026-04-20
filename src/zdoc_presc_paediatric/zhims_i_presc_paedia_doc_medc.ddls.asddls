@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Base View: Paediatric Prescription Doc Medicine - Item'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZHIMS_I_PRESC_PAEDIA_DOC_MEDC
  as select from zpaediat_medc
  association to parent ZHIMS_I_PRESC_PAEDIA as _presc on  $projection.OpdBill = _presc.OpdBill
                                                       and $projection.Zuid    = _presc.Zuid

{
  key zuid            as Zuid,
  key opd_bill        as OpdBill,
  key slno            as Slno,
      medcinname      as Medcinname,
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
