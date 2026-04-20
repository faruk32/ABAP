@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for Discharge CTVS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_DISCH_CTVS
  as select from zipd_disch_ctvs     as discharge
  //  **************************************
  //  location wise fiteration added on 19.09.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = discharge.paitentid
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
  composition [*] of ZHIMS_I_DISCH_CTVSTY_ITEM as _child
{
  key discharge.paitentid,
  key discharge.adm_id,
  key discharge.discharge_id,
      discharge.zpatientname,
      discharge.ddate,
      discharge.dtime,
      discharge.dsumm_ty,
      discharge.dsummary,
      discharge.attachment,
      discharge.mimetype,
      discharge.filename,
      @Semantics.user.createdBy: true
      discharge.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      discharge.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      discharge.zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      discharge.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      discharge.zlastchanged    as Zlastchanged,
      _child
}
