@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Bill Basic View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true

define root view entity ZHIMS_I_OPD_BILL
  as select from zopd_bill           as opdbill
  //  **************************************
  //  location wise fiteration added on 19.09.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = opdbill.patient_id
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
  composition [*] of zhims_i_clinicz_book as _child
  composition [*] of ZHIM_I_SERVICES      as _child1
  composition [*] of ZHIMS_I_OPD_RCPT     as _rcpt
  composition [*] of ZHIMS_I_OPD_LAB_LOG     as _lab
  composition [*] of ZHIMS_I_OPD_REF_LOG     as _refund_log
{ 
      //  key patient_id,
      @EndUserText.label: 'OPD Bill'
  key opdbill.opd_bill,
      @Search.defaultSearchElement: true
  key opdbill.payer,
  key opdbill.payeruhid,
      opdbill.opd_bill_no,
      opdbill.payername,
      opdbill.so,
      opdbill.patient_id,
      //      pat_reg.zloc_detl as location,
      opdbill.pat_name,
      opdbill.scheme,
      opdbill.ref,
      opdbill.vdate,
      opdbill.zdate,
      opdbill.ztime,
      opdbill.tpa_cor,
      opdbill.pat_src,
      @Search.defaultSearchElement: true
      opdbill.ext_doctor,
      @Search.defaultSearchElement: true
      opdbill.int_doctor,
      opdbill.either,
      opdbill.bill_settle,
      opdbill.typeofcase,
      opdbill.cuky_field,
      opdbill.rcpt_flag,
      opdbill.srdiscount,
      @Semantics.amount.currencyCode: 'cuky_field'
      opdbill.gross_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      opdbill.discount,
      @Semantics.amount.currencyCode: 'cuky_field'
      opdbill.amount,
      opdbill.bill_ref,
      @Semantics.amount.currencyCode: 'cuky_field'
      opdbill.other_amount,
      opdbill.oref,
      @Semantics.amount.currencyCode: 'cuky_field'
      opdbill.net_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      opdbill.refund_amount,
      opdbill.refundedby,
      opdbill.refunddate,
      @Semantics.amount.currencyCode: 'cuky_field'
      opdbill.cancel_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      opdbill.due_amount,
      @Semantics.amount.currencyCode: 'cuky_field'
      opdbill.rcpt_amount,
      opdbill.attachment,
      opdbill.mimetype,
      opdbill.filename,
      opdbill.pres_attachment,
      opdbill.pres_mimetype,
      opdbill.pres_filename,
      opdbill.rcpt_attachment,
      opdbill.rcpt_mimetype,
      opdbill.rcpt_filename,
      @Semantics.user.createdBy: true
      opdbill.zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      opdbill.zcreatedat,
      @Semantics.user.lastChangedBy: true
      opdbill.zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      opdbill.zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      opdbill.zlastchanged,
      _child,
      _child1,
      _rcpt,
      _lab,
      _refund_log,
      case
        when opdbill.either = 'OPD SERVIC'
        then cast( '' as abap_boolean )        -- Visible (Hidden = False)
        else cast( 'X' as abap_boolean )       -- Hidden  (Hidden = True)
      end       as HideService,

      case
              when opdbill.either = 'CL BOOKING'
              then cast( '' as abap_boolean )  -- Visible (Hidden = False)
              else cast( 'X' as abap_boolean ) -- Hidden  (Hidden = True)
            end as HideClinic
}

