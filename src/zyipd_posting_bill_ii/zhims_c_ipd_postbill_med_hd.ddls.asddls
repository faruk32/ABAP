@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View ZHIMS_I_IPD_POSTBILL_MED_HD'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_POSTBILL_MED_HD as projection on ZHIMS_I_IPD_POSTBILL_MED_HD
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
    zcreatedby,
    zcreatedat,
    zchngdby,
    zlcllastchanged,
    zlastchanged,
    /* Associations */
    _MED : redirected to composition child ZHIMS_C_IPD_POSTBILL_MED,
    _ROOT : redirected to parent ZHIMS_C_IPD_POSTBILL_HD
}
