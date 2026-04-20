@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view : ZIPD_SPR_ITEM'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zhims_i_zipd_spr_item
  as select from zipd_spr_item
  association        to parent zhims_i_zipd_spr as _parent        on  $projection.AdmId     = _parent.AdmId
                                                                  and $projection.Sprno     = _parent.Sprno
                                                                  and $projection.Patientid = _parent.Patientid
                                                                  and $projection.Zdate     = _parent.Zdate
  association [0..1] to ZI_SERVICE_CONFIG       as _ServiceConfig on  $projection.Matnr = _ServiceConfig.Material //added by Pritam for service tagging, on 11-02-26
{
  key adm_id          as AdmId,
  key patientid       as Patientid,

  key sprno           as Sprno,
  key zdate           as Zdate,
  key slno            as Slno,
      bedno           as Bedno,
      bedtyp          as Bedtyp,
      payer           as Payer,
      payeruhid       as Payeruhid,
      payerdes        as Payerdes,
      quan_field      as QuanField,
      matnr           as Matnr,
      sarvpackage     as Sarvpackage,
//      service_tag     as ServiceTag,            //added by Pritam for service tagging, on 13-02-26
//      criticality     as ServiceCriticality,    //added by Pritam for service tagging, on 16-02-26

      case _ServiceConfig.ServiceType       //added by Pritam for service tagging, on 11-02-26
      when 'E' then 'External Service'
//      when 'I' then 'Internal Service'
      else ''

      //      else 'Internal Service'
      end             as ServiceTypeTag,

      case _ServiceConfig.ServiceType
      when 'E' then 1  -- Red Color for External
      else 0           -- Neutral/No Color for Internal
      end             as ServiceTypeCriticality,

      matgrp          as Matgrp,
      @Semantics.quantity.unitOfMeasure: 'QuanField'
      zqty            as Zqty,
      cuky_field      as CukyField,
      @Semantics.amount.currencyCode: 'CukyField'
      charge          as Charge,
      @Semantics.amount.currencyCode: 'CukyField'
      amt             as Amt,
      cancle          as Cancle,
      cancel_rsn      as Cancelrsn,
      calremarks      as Calremarks,
      remark          as Remark,
      candt           as Candt,
      cancelby        as Cancelby,
      boolean         as Boolean,
      apprv           as Apprv,
      doctorid,
      doctorname,
      pharbill,
      @Semantics.user.createdBy: true
      zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged,
      _parent,
      _ServiceConfig
}
