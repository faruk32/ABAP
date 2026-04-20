@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for IPD Surgery header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_IPD_SURG_HDR
  as select from zipd_surg_hdr
  as surg
  //  **************************************
  //  location wise fiteration added on 19.09.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = surg.patientid
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb           = $session.user
                                                and(
                                                  (
                                                    uloc.Location         = pat_reg.zloc_detl
                                                  )
                                                  or(
                                                    uloc.Location         = ''
                                                    and pat_reg.zloc_detl = 'KOLKATA'
                                                    or pat_reg.zloc_detl  = 'SILIGURI'
                                                  )
                                                )
  //  **************************************
  composition [*] of ZHIMS_I_IPD_SURG_PRO_I  as _proc
  composition [*] of ZHIMS_I_IPD_SURG_ROLE_I as _role
  composition [*] of ZHIMS_I_IPD_SURG_DRUG_I as _drug
  composition [*] of ZHIMS_I_IPD_SURG_MATE_I as _mate
{
  key surg.admid           as Admid,
  key surg.patientid       as Patientid,
  key surg.sydate          as Sydate,
      surg.typeof,
      surg.patname         as Patname,
      surg.des             as Des,
      surg.medmovdoc       as Medmovdoc,
      surg.sytime          as Sytime,
      surg.sursdat         as Sursdat,
      surg.surstime        as Surstime,
      surg.suredat         as Suredat,
      surg.suretime        as Suretime,
      surg.cuky_field      as CukyField,
      @Semantics.amount.currencyCode : 'CukyField'
      surg.surgeon         as Surgeon,
      @Semantics.amount.currencyCode : 'CukyField'
      surg.anesthetist     as Anesthetist,
      @Semantics.amount.currencyCode : 'CukyField'
      surg.assistant       as Assistant,
      @Semantics.amount.currencyCode : 'CukyField'
      surg.othspc          as Othspc,
      surg.orgunit         as Orgunit,
      surg.durgpre         as Durgpre,
      @Semantics.amount.currencyCode : 'CukyField'
      surg.drugamt         as Drugamt,
      @Semantics.amount.currencyCode : 'CukyField'
      surg.netamt          as Netamt,
      @Semantics.amount.currencyCode : 'CukyField'
      surg.cancelamt       as Cancelamt,
      @Semantics.user.createdBy: true
      surg.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      surg.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      surg.zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      surg.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      surg.zlastchanged    as Zlastchanged,
      _proc,
      _role,
      _drug,
      _mate
}
