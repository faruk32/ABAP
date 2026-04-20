@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View For Posting Bill Surgery Head'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_IPD_POBILL_HD_PACKAGE
  as select from zyipd_postbil_hd
  composition [*] of ZHIMS_I_IPD_POBILLADM_PKG_HDR     as _PACKAGE
  association [0..*] to ZHIMS_I_IPD_POBILLADM_PKG_DT   as _dt     on  $projection.patient_id = _dt.patient_id
                                                                  and $projection.adm_id     = _dt.adm_id
  association [0..*] to ZHIMS_I_IPD_POBILLADM_PKG_SUB  as _subhdr on  $projection.patient_id = _subhdr.patient_id
                                                                  and $projection.adm_id     = _subhdr.adm_id
  association [0..*] to ZHIMS_I_IPD_POBILLADM_PKG_SRV  as _srv    on  $projection.patient_id = _srv.patient_id
                                                                  and $projection.adm_id     = _srv.adm_id
  association [0..*] to ZHIMS_I_IPD_POBILLADM_PKG_ROLE as _role   on  $projection.patient_id = _role.patient_id
                                                                  and $projection.adm_id     = _role.adm_id
{
  key patient_id,
  key adm_id,
      either,
      ipd_bill,
      patname,
      zdate,
      ztime,
      status,
      tparefno,
      statcount,
      @Semantics.amount.currencyCode: 'Cuky'
      secamt,
      @Semantics.amount.currencyCode: 'Cuky'
      gross_amount,
      @Semantics.amount.currencyCode: 'Cuky'
      befr_gross_amount,
      @Semantics.amount.currencyCode: 'Cuky'
      package_amount,
      @Semantics.amount.currencyCode: 'Cuky'
      excess_amount,
      @Semantics.amount.currencyCode: 'Cuky'
      service_charge,
      disc_per,
      @Semantics.amount.currencyCode: 'Cuky'
      zdisc_amt,
      @Semantics.amount.currencyCode: 'Cuky'
      znet_amt,
      @Semantics.amount.currencyCode: 'Cuky'
      amount,
      @Semantics.amount.currencyCode: 'Cuky'
      afterd_net_amount,
      @Semantics.amount.currencyCode: 'Cuky'
      annex_gross_amount,
      @Semantics.amount.currencyCode: 'Cuky'
      annex_service_charge,
      @Semantics.amount.currencyCode: 'Cuky'
      annex_znet_amt,
      inadd_items,
      @Semantics.amount.currencyCode: 'Cuky'
      non_sec_amt,
      @Semantics.amount.currencyCode: 'Cuky'
      co_payment_amt,
      approved,
      gstin_no,
      cuky,
      proattachment,
      profilename,
      promimetype,
      finalattachment,
      finalfilename,
      finalmimetype,
      part2attachment,
      part2filename,
      part2mimetype,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.user.lastChangedBy: true
      zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      _dt,
      _subhdr,
      _srv,
      _role,
      _PACKAGE
}
