@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for IPD BED TRANSFER'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_POSTBILL_BED_ITEM
  as select from zipd_bed_item
  association to parent ZHIMS_I_IPD_POSTBILL_BED as _parent on  $projection.PatientId = _parent.PatientId
                                                   and $projection.AdmId     = _parent.AdmId
{
  key patient_id      as PatientId,
  key adm_id          as AdmId,
  key sl_no           as SlNo,
      presentbedid    as Presentbedid,
      presentbed      as Presentbed,
      pre_rate_typ    as Preratetyp,
      changablebedid  as Changablebedid,
      changablebed    as Changablebed,
      fromdt          as Fromdt,
      todt            as Todt,
      eff_time        as Efftime,
      noofdays        as Noofdays,
      cuky_field      as CukyField,
      @Semantics.amount.currencyCode: 'CukyField'
      charge          as Charge,
      @Semantics.amount.currencyCode: 'CukyField'
      rate            as Rate,
      chgbl_rate_typ  as Chgblratetyp,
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
      _parent
}
