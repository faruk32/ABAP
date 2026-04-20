@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pharmacy: Advanced Receipt Header'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZPHAR_ADV_RCPT
  as select from zphar_adv_rcpt
  //  association[1..*] to zphar_adv_rcpt_i as _ph_adv_rcpt_itm on $projection.BillNo = _ph_adv_rcpt_itm.bill_no
  composition [1..*] of ZHIMS_I_ZPHAR_ADV_RCPT_ITEM as _ph_adv_rcpt_itm
{
  key bill_no                                                             as BillNo,
  key zpatient_id                                                         as ZpatientId,
  key advrcptno                                                           as Advrcptno,
      zfname                                                              as Zfname,
      zmname                                                              as Zmname,
      zlname                                                              as Zlname,
      concat_with_space( concat_with_space(zfname, zmname, 1), zlname, 1) as concatenated_name,
      zdate                                                               as Zdate,
      ztime                                                               as Ztime, 
      @Semantics.amount.currencyCode: 'cuky'
      recpt_amt                                                           as RecptAmt,
      zrevsl_resn                                                         as ZrevslResn,
      cuky                                                                as Cuky,
      attachment,
      mimetype,
      filename,
      zlcllastchanged                                                     as Zlcllastchanged,
      zlastchanged                                                        as Zlastchanged,
      _ph_adv_rcpt_itm
}
