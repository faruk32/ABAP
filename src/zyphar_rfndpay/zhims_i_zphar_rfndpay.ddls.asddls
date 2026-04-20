@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View: Pharmacy Refund Payout'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_zphar_rfndpay
  as select from zphar_rfndpay
  composition [1..*] of ZHIMS_I_zphar_rfndpay_item as _phar_rfndpay_item
{
  key zpatient_id     as ZpatientId,
  key zrfnd_bill_no   as ZrfndBillNo,
  key zrfnd_pay_no    as ZrfndPayNo,
      zfname          as Zfname,
      zmname          as Zmname,
      zlname          as Zlname,
      zdate           as Zdate,
      ztime           as Ztime,
      zrefund         as Zrefund,
      @Semantics.amount.currencyCode: 'cuky'
      amount          as Amount,
      zpaymnt_mode    as ZpaymntMode,
      cheque_dd_no    as ChequeDdNo,
      ztran_date      as ZtranDate,
      zbank           as Zbank,
      zrevsl_resn     as ZrevslResn,
      cuky            as Cuky,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged,
      _phar_rfndpay_item
      //          _association_name // Make association public
}
