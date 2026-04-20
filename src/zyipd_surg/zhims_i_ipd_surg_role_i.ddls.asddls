@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for IPD Surgery Role Play item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_SURG_ROLE_I
  as select from zipd_surg_role_i
  association to parent ZHIMS_I_IPD_SURG_HDR as _parent on  $projection.Patientid = _parent.Patientid
                                                        and $projection.Admid     = _parent.Admid
                                                        and $projection.Sydate    = _parent.Sydate
{
  key admid           as Admid,
  key patientid       as Patientid,
  key itemno          as Itemno,
  key sydate          as Sydate,
      hosdoc          as Hosdoc,
      rolepl          as Rolepl,
      cuky_field      as CukyField,
      @Semantics.amount.currencyCode :'CukyField'
      fees            as Fees,
      cancel_rsn      as Cancelrsn,
      remarks         as Remarks,
      cancel          as Cancel,
      candt           as Candt,
      cancelby        as Cancelby,
      zcreatedby      as Zcreatedby,
      zcreatedat      as Zcreatedat,
      zchngdby        as Zchngdby,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged,
      _parent
}
