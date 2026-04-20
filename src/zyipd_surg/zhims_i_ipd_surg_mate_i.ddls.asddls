@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for IPD Surgery Material item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_SURG_MATE_I
  as select from zipd_surg_mate_i
  association to parent ZHIMS_I_IPD_SURG_HDR as _parent on  $projection.Patientid = _parent.Patientid
                                                        and $projection.Admid     = _parent.Admid
                                                        and $projection.Sydate    = _parent.Sydate
{
  key admid           as Admid,
  key patientid       as Patientid,
  key itemno          as Itemno,
  key sydate          as Sydate,
      sursdat         as Sursdat,
      surstime        as Surstime,
      suredat         as Suredat,
      suretime        as Suretime,
      matnr           as Matnr,
      matgrp          as Matgrp,
      material        as Material,
      otroom          as Otroom,
      cuky            as Cuky,
      @Semantics.amount.currencyCode :'Cuky'
      rate            as Rate,
      conremarks      as Conremarks,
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
