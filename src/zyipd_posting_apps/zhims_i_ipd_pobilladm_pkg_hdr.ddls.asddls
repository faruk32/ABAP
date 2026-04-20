@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for IPD Admission PKG'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define view entity ZHIMS_I_IPD_POBILLADM_PKG_HDR
  as select from zipd_adm_pack_hd
  as adm
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = adm.patient_id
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
  association to parent ZHIMS_I_IPD_POBILL_HD_PACKAGE as _ROOT on  $projection.patient_id = _ROOT.patient_id
                                                               and $projection.adm_id     = _ROOT.adm_id                                              
  composition [1..*] of ZHIMS_I_IPD_POBILLADM_PKG_DT   as _dt
  composition [1..*] of ZHIMS_I_IPD_POBILLADM_PKG_SUB  as _subhdr
  composition [1..*] of ZHIMS_I_IPD_POBILLADM_PKG_SRV  as _srv
  composition [1..*] of ZHIMS_I_IPD_POBILLADM_PKG_ROLE as _role
  
{

  key adm.zuuid,
  key adm.adm_id,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key adm.patient_id,

  key adm.admpack,
      adm.admpack_dtl,
      adm.noday_stay,
      @Semantics.amount.currencyCode: 'cuky'
      adm.pack_amount,
      @Semantics.amount.currencyCode: 'cuky'
      adm.sertax,
      adm.surgery,
      adm.cuky,
      adm.validfrom,
      adm.validto,
      adm.dbillfrom,
      adm.dbillto,
      @Semantics.user.createdBy: true
      adm.zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      adm.zcreatedat,
      @Semantics.user.lastChangedBy: true
      adm.zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      adm.zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      adm.zlastchanged,
      _dt,
      _subhdr,
      _srv,
      _role,
      _ROOT
}
