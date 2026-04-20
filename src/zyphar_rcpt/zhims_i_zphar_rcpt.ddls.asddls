@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pharmacy Receipt : Root View'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_zphar_rcpt
  as select from zphar_rcpt          as _phar
  //  **************************************
  //  location wise fiteration added on 14.10.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = _phar.zpatient_id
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
  composition [1..*] of ZHIMS_I_zphar_rcpt_itm as _rcpt_itm
  //composition of target_data_source_name as _association_name
  //association[1..*] to zphar_rcpt_itm as _rcpt_itm on $projection.BillNo = _rcpt_itm.bill_no
{
  key _phar.bill_no         as BillNo,
  key _phar.zpatient_id     as ZpatientId,
  key _phar.rcptno          as Rcptno,
      _phar.zpatient_name   as PAT_NAME,
      _phar.zfname          as Zfname,
      _phar.zmname          as Zmname,
      _phar.zlname          as Zlname,
      _phar.zphar_no        as ZpharNo,
      _phar.zdate           as Zdate,
      _phar.ztime           as Ztime,
      @Semantics.amount.currencyCode: 'cuky'
      _phar.total_due_amt   as TotalDueAmt,
      @Semantics.amount.currencyCode: 'cuky'
      _phar.recpt_amt       as RecptAmt,
      _phar.zrevsl_resn     as ZrevslResn,
      _phar.customer_status as Customerstatus,
      _phar.cuky            as Cuky,
      _phar.rcpt_attachment,
      _phar.rcpt_mtype,
      _phar.rcpt_filename,
      @Semantics.user.createdBy: true
      _phar.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      _phar.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      _phar.zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      _phar.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      _phar.zlastchanged    as Zlastchanged,
      _rcpt_itm
      // _association_name // Make association public
}
