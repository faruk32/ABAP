@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pharmacy: Refund Header Base View'
@Metadata.ignorePropagatedAnnotations: true

define root view entity ZHIMS_I_zphar_rfnd
  as select from zphar_rfnd          as _phar
  //  **************************************
  //  location wise fiteration added on 14.10.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = _phar.uhid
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
  composition [1..*] of ZHIMS_I_zphar_rfnd_item     as _phar_rfnd_item
  composition [1..*] of ZHIMS_I_PHAR_REFUND_PARTIAL as _PHAR_RFND_PARTIAL
{

  key    _phar.zrefund            as Zrefund,
  key    _phar.zrfnd_bill_no      as zrfndBillNo,
         _phar.uhid               as UHID,
         _phar.zpatient_id        as ZpatientId,

         //         zfname                                                                 as zfname,
         //         zmname                                                                 as zmname,
         //         zlname                                                                 as zlname,
         _phar.zpatient_name      as ZpatientName,
         _phar.payername          as payername,
         //         $session.system_date as zdate,
         _phar.zcust_status       as ZcustStatus,
         _phar.zdate              as Zdate,
         _phar.ztime              as Ztime,
         @Semantics.amount.currencyCode: 'cuky'
         _phar.amount             as Amount,
         @Semantics.amount.currencyCode: 'cuky'
         _phar.total_ref_amt      as TotalRefAmt,
         @Semantics.amount.currencyCode: 'cuky'
         _phar.final_adj_bill_amt as FinalAdjBillAmt,
         _phar.zpaymnt_mode       as ZpaymntMode,
         _phar.cheque_dd_no       as ChequeDdNo,
         _phar.ztran_date         as ZtranDate,
         _phar.zbank              as Zbank,
         _phar.zrevsl_resn        as ZrevslResn,
         _phar.cuky               as Cuky,
         _phar.stdrefundno        as Stdrefundno,
         _phar.attachment,
         _phar.mimetype,
         _phar.filename,
         @Semantics.user.createdBy: true
         _phar.zcreatedby         as Zcreatedby,
         @Semantics.systemDateTime.createdAt: true
         _phar.zcreatedat         as Zcreatedat,
         @Semantics.user.lastChangedBy: true
         _phar.zchngdby           as Zchngdby,
         @Semantics.systemDateTime.localInstanceLastChangedAt: true
         _phar.zlcllastchanged    as Zlcllastchanged,
         @Semantics.systemDateTime.lastChangedAt: true
         _phar.zlastchanged       as Zlastchanged,
         _phar_rfnd_item,
         _PHAR_RFND_PARTIAL

}
