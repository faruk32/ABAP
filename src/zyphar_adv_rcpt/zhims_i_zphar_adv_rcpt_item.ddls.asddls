@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pharmacy: Advanced Receipt Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_ZPHAR_ADV_RCPT_ITEM as select from zphar_adv_rcpt_i
association to parent ZHIMS_I_ZPHAR_ADV_RCPT as _adv_rcpt on $projection.BillNo = _adv_rcpt.BillNo
                                                          and $projection.ZpatientId = _adv_rcpt.ZpatientId
                                                          and $projection.Advrcptno  = _adv_rcpt.Advrcptno
{
    key zphar_adv_rcpt_i.bill_no as BillNo,
    key zphar_adv_rcpt_i.zpatient_id as ZpatientId,
    key zphar_adv_rcpt_i.advrcptno as Advrcptno,
    key zphar_adv_rcpt_i.item_no as ItemNo,
    zphar_adv_rcpt_i.zpaymnt_mode as ZpaymntMode,
    @Semantics.amount.currencyCode: 'cuky'
    zphar_adv_rcpt_i.zamt as Zamt,
    zphar_adv_rcpt_i.zmerchant_bank as ZmerchantBank,
    zphar_adv_rcpt_i.trace_no as TraceNo,
    zphar_adv_rcpt_i.apprvl_code as ApprvlCode,
    zphar_adv_rcpt_i.ecs_no as EcsNo,
    zphar_adv_rcpt_i.cheque_dd_no as ChequeDdNo,
    zphar_adv_rcpt_i.zdate as Zdate,
    zphar_adv_rcpt_i.zbank as Zbank,
    zphar_adv_rcpt_i.cuky as Cuky,
    zphar_adv_rcpt_i.zlcllastchanged as Zlcllastchanged,
    zphar_adv_rcpt_i.zlastchanged as Zlastchanged,
   _adv_rcpt
}
