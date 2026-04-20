@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for zpharmacy_bill'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_POSTBILL_MED_HD
  as select from zpharmacy_bill
    association to parent ZHIMS_I_IPD_POSTBILL_HD as _ROOT on  $projection.zpatient_id = _ROOT.patient_id
                                                        and $projection.adm_id    = _ROOT.adm_id
  composition [*] of  ZHIMS_I_IPD_POSTBILL_MED as _MED 
{
  key zpatient_id,
  key zphar_bill_no,
  key adm_id,
  key stlocation,
      so,
      med_mov_doc,
      pat_name,
      mobile,
      address,
      pincode,
      payername,
      bedid,
      packagedets,
      zdate,
      zeff_date,
      zeff_time,
      zprv_bill_no,
      zprv_bill_desc,
      zcust_status,
      indentno,
      indentfloor,
      indentstatus,
      indentcond,
      customer_status,
      zipd_patient_id,
      zopd_patient_id,
      zreg_patient_id,
      zext_cust,
      zref_dr,
      zhosp_dr,
      zbill_setlmnt,
      zbased_on,
      zmanual_bill_no,
      cuky_field,
      @Semantics.amount.currencyCode: 'cuky_field'
      zgross_amt,
      @Semantics.amount.currencyCode: 'cuky_field'
      zdisc_amt,
      @Semantics.amount.currencyCode: 'cuky_field'
      znet_amt,
      @Semantics.amount.currencyCode: 'cuky_field'
      zdue_amt,
      @Semantics.amount.currencyCode: 'cuky_field'
      zrcpt_amt,
      @Semantics.amount.currencyCode: 'cuky_field'
      zcancel_amt,
      attachment,
      mimetype,
      filename,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby,
      //      @Semantics.user.lastChangedBy: true
      //      zchngdat        as ZchngdAt,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      _ROOT,
      _MED
}
