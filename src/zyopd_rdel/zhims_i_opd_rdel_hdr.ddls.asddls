@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for OPD Report Delivery'
define root view entity ZHIMS_I_OPD_RDEL_HDR
  as select from zopd_rdel_hdr
//  composition [*] of ZHIMS_I_OPD_RDEL_item as _child
  composition [*] of zhims_i_opd_rdel_service as _service
{

  key zbill_no        as ZbillNo,
      @Semantics.amount.currencyCode: 'Cuky'
      amount_due      as AmountDue,
      cuky            as Cuky,
      @Semantics.systemDateTime.lastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.createdAt:     true
      zlastchanged    as Zlastchanged,
//      _child,
      _service
      //    _association_name // Make association public
}
