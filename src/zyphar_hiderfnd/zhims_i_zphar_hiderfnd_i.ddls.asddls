@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Base View: Pharmacy Hide Refund Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_zphar_hiderfnd_i
  as select from zphar_hiderfnd_i
  association to parent ZHIMS_I_zphar_hiderfnd as _zphar_hiderfnd on $projection.ZhideRefundNo = _zphar_hiderfnd.ZhideRefundNo
                                                                and $projection.ZpatientId = _zphar_hiderfnd.ZpatientId
{
  key zhide_refund_no as ZhideRefundNo,
  key zitem_no        as ZitemNo,
  key zpatient_id     as ZpatientId,
      refund          as Refund,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.LastChangedAt: true
      zlastchanged    as Zlastchanged,
      _zphar_hiderfnd
}
