@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for ZYIPD_POSTBIL_HD'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_IPD_POSTBILL_HD
  as select from zyipd_postbil_hd
  composition [*] of ZHIMS_I_IPD_POSTBILL_DOC       as _DOC
  composition [*] of ZHIMS_I_IPD_POSTBILL_MED_HD    as _MEDHD
  association [0..*] to ZHIMS_I_IPD_POSTBILL_MED    as _MED on  $projection.patient_id = _MED.zpatient_id
                                                            and $projection.adm_id     = _MED.adm_id
  composition [*] of ZHIMS_I_IPD_POSTBILL_SPR_HD    as _SPRHD
  association [0..*] to ZHIMS_I_IPD_POSTBILL_SPR    as _SPR on  $projection.patient_id = _SPR.patientid
                                                            and $projection.adm_id     = _SPR.adm_id
//  composition [*] of ZHIMS_I_IPD_POSTBILL_SURG_DRUG as _SURGDR
//  composition [*] of ZHIMS_I_IPD_POSTBILL_SURG_MATE as _SURGMA
//  composition [*] of ZHIMS_I_IPD_POSTBILL_SURG_ROLE as _SURGRO
  composition [*] of ZHIMS_I_IPD_POSTBILL_DEL_ITEM  as _DELITEM
  //  composition of target_data_source_name as _association_name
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
      _DOC,
      _MEDHD,
      _MED,
      _SPRHD,
      _SPR,
//      _SURGDR,
//      _SURGMA,
//      _SURGRO,
      _DELITEM
      //    _association_name // Make association public
}
