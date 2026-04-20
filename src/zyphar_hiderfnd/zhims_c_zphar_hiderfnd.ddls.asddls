@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View: Pharmacy Hide Refund'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_zphar_hiderfnd
  provider contract transactional_query
  as projection on ZHIMS_I_zphar_hiderfnd
{
      
  key ZhideRefundNo,
      
  key ZpatientId,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _zphar_hiderfnd_i : redirected to composition child ZHIMS_C_ZPHAR_HIDERFND_I
}
