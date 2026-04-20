@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Mis For All Type of OPD Bill Refund'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZMIS_OPD_REFUND
  as select from    ZHIMS_I_OPD_BILL     as _header
    left outer join ZHIM_I_SERVICES      as _service on  _header.opd_bill    = _service.opd_id
                                                     and _header.either      = 'OPD SERVIC'
                                                     and _service.refundedby is not initial

    left outer join zhims_i_clinicz_book as _clinic  on  _header.opd_bill   = _clinic.opd_id
                                                     and _header.either     = 'CL BOOKING'
                                                     and _clinic.refundedby is not initial
{
  key _header.opd_bill                       as billno,
  key concat('R', _header.opd_bill)          as RFNDNO,
  key _header.payer,
  key _header.payeruhid,

  key cast( case when _header.either = 'OPD SERVIC'
                          then _service.slno
                 when _header.either = 'CL BOOKING'
                          then _clinic.slno
                 else '000'
            end as abap.numc( 3 ) )          as slno,

      _header.payername,
      _header.patient_id,
      _header.pat_name,

      @EndUserText.label: 'Bill Date'
      _header.zdate,
      _header.ztime,
      _header.either,

      cast( case when _header.either = 'OPD SERVIC'
                         then _service.refundmode
                 when _header.either = 'CL BOOKING'
                         then _clinic.refundmode
                 else '000'
            end as abap.char( 20 ) )         as paymentmode,

      _header.cuky_field,
      @Semantics.amount.currencyCode: 'cuky_field'
      _header.gross_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      _header.discount,
      @Semantics.amount.currencyCode: 'cuky_field'
      _header.amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      _header.net_amount,

      -- 1. Corrected Logic for dynamic Refund Amount at the child level
      @Semantics.amount.currencyCode: 'cuky_field'
      cast( case
              when _header.either = 'OPD SERVIC' and _header.refund_amount < _service.amount
              then _header.refund_amount
              when _header.either = 'OPD SERVIC' and _header.refund_amount >= _service.amount
              then _service.amount
              when _header.either = 'CL BOOKING' and _header.refund_amount < _clinic.amount
              then _header.refund_amount
              when _header.either = 'CL BOOKING' and _header.refund_amount >= _clinic.amount
              then _clinic.amount
              else cast (0 as zamount)
            end as zamount preserving type ) as refundamount,

      @EndUserText.label: 'Refund Date'
      cast( case when _header.either = 'OPD SERVIC'
                         then _service.refunddate
                 when _header.either = 'CL BOOKING'
                         then _clinic.refunddate
                 else null
            end as zdate preserving type )   as refunddate,

      cast( case when _header.either = 'OPD SERVIC'
                         then _service.refundedby
                 when _header.either = 'CL BOOKING'
                         then _clinic.refundedby
                 else ''
            end as abap.char( 120 ) )        as refundedby,

      -- Exposing refundstatus to match your expected output
      cast( case when _header.either = 'OPD SERVIC'
                         then _service.refundstatus
                 when _header.either = 'CL BOOKING'
                         then _clinic.refundstatus
                 else ''
            end as abap.char( 20 ) )         as refundstatus,

      @Semantics.amount.currencyCode: 'cuky_field'
      _header.due_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      _header.rcpt_amount
}
where
          _header.refund_amount > 0.00
  -- 2. This filter ensures that items like child.slno = 3 are excluded from the results
  and(
    (
          _header.either        = 'OPD SERVIC'
      and _service.refundedby   is not initial
    )
    or(
          _header.either        = 'CL BOOKING'
      and _clinic.refundedby    is not initial
    )
  )
