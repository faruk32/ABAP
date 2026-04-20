@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View: Pharmacy Hide Refund'
@Metadata.ignorePropagatedAnnotations: true

define root view entity ZHIMS_I_zphar_hiderfnd
  as select from zphar_hiderfnd
  composition [1..*] of ZHIMS_I_zphar_hiderfnd_i as _zphar_hiderfnd_i
{
  key zhide_refund_no as ZhideRefundNo,
  key zpatient_id     as ZpatientId,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged,
      _zphar_hiderfnd_i
}
