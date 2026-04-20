@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View For Posting Bill Surgery Head'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_IPD_POBILL_HD_SURGERY
  as select from zyipd_postbil_hd
  composition [*] of ZHIMS_I_IPD_PROBILL_SURG_DTLS     as _surgery
  association [0..*] to ZHIMS_I_IPD_POSTBILL_SURG_DRUG as _SURGDR on  $projection.patient_id = _SURGDR.patientid
                                                                  and $projection.adm_id     = _SURGDR.admid
  association [0..*] to ZHIMS_I_IPD_POSTBILL_SURG_MATE as _SURGMA on  $projection.patient_id = _SURGMA.patientid
                                                                  and $projection.adm_id     = _SURGMA.admid
  association [0..*] to ZHIMS_I_IPD_POSTBILL_SURG_ROLE as _SURGRO on  $projection.patient_id = _SURGRO.patientid
                                                                  and $projection.adm_id     = _SURGRO.admid
  association [0..*] to ZHIMS_I_IPD_POSTBILL_SURG_PRO  as _SURGPR on  $projection.patient_id = _SURGPR.patientid
                                                                  and $projection.adm_id     = _SURGPR.admid
                                                                  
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
      _surgery,
      _SURGDR,
      _SURGMA,
      _SURGRO,
      _SURGPR
}
