@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Bill Basic View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_REFUND_HDR_MIS
  as select from zopd_bill           as OPDBILL
  //*********************************
  //  location wise fiteration added on 19.09.2025
  //*********************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = OPDBILL.patient_id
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
  //*********************************
  composition [0..*] of ZHIMS_I_REFUND_CLINICZ_MIS as _CLINICZ
  composition [0..*] of ZHIMS_I_REFUND_SERVICE_MIS as _SERVICE
{
      //  key patient_id,
  key OPDBILL.opd_bill,
  key OPDBILL.payer,
      OPDBILL.payeruhid,
      OPDBILL.so,
      OPDBILL.patient_id,
      OPDBILL.scheme,
      OPDBILL.ref,
      OPDBILL.vdate,
      OPDBILL.tpa_cor,
      OPDBILL.pat_src,
      OPDBILL.ext_doctor,
      OPDBILL.int_doctor,
      OPDBILL.either,
      OPDBILL.bill_settle,
      OPDBILL.cuky_field,
      @Semantics.amount.currencyCode: 'cuky_field'
      OPDBILL.gross_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      OPDBILL.discount,
      @Semantics.amount.currencyCode: 'cuky_field'
      OPDBILL.amount,
      OPDBILL.bill_ref,
      @Semantics.amount.currencyCode: 'cuky_field'
      OPDBILL.other_amount,
      OPDBILL.oref,
      @Semantics.amount.currencyCode: 'cuky_field'
      OPDBILL.net_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      OPDBILL.refund_amount,
      OPDBILL.zlcllastchanged,
      OPDBILL.zlastchanged,
      _CLINICZ,
      _SERVICE

}
