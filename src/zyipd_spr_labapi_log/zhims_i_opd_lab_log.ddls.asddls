@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Bill Service LAB API LOG'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_OPD_LAB_LOG
  as select from ZHIMS_I_OPD_LAB_LOG_W
  association to parent ZHIMS_I_OPD_BILL as _parent on  $projection.AdmId     = _parent.payer
                                                    and $projection.Sprno     = _parent.opd_bill
                                                    and $projection.Patientid = _parent.payeruhid
{
  key AdmId           as AdmId,
  key Patientid       as Patientid,
  key Sprno           as Sprno,
  key Zdate           as Zdate,
      Ztime           as Ztime,
      Url             as Url,
      Json            as Json,
      Flag            as Flag,
      statuscode,
      responsetext,
      SystemDate      as SystemDate,
      SystemTime      as SystemTime,
      Zcreatedby,
      Zcreatedat,
      Zlcllastchanged as zlcllastchanged,
      Zlastchanged    as zlastchanged,
      _parent
}
