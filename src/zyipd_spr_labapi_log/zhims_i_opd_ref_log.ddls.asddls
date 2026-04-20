@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Bill Service Refund Log'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_OPD_REF_LOG
  as select from ZHIMS_I_OPD_REF_LOG_W
  association to parent ZHIMS_I_OPD_BILL as _parent on  $projection.AdmId     = _parent.payer
                                                    and $projection.Sprno     = _parent.opd_bill
                                                    and $projection.Patientid = _parent.payeruhid
{
  key Logid,
  key Status,
  key AdmId,
  key Patientid,
  key Sprno,
  key Zdate,
      Ztime,
      Url,
      Json,
      Flag,
      SystemDate,
      SystemTime,
      Statuscode,
      Responsetext,
      Zcreatedby,
      Zcreatedat,
      Zchngdby,
      Zlcllastchanged,
      Zlastchanged,
      _parent
}
