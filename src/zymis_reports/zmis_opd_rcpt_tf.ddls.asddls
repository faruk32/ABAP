@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD receipt with refund'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

@Metadata.allowExtensions: true
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ]  } */
define root view entity ZMIS_OPD_RCPT_TF
  as select from ZTF_OPD_RCPT        as opd_rcpt
  //  **************************************
  //  location wise fiteration added on 30.10.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = opd_rcpt.ZpatientId
  //*************************************************
  association [1] to ZHIMS_I_OPD_BILL    as _opdbill         on $projection.BillNo = _opdbill.opd_bill
  association [1] to I_BusinessUserBasic as _RefundZchngdby  on $projection.RefundZchngdby = _RefundZchngdby.UserID
  association [1] to I_BusinessUserBasic as _ReceiptZchngdby on $projection.ReceiptZchngdby = _ReceiptZchngdby.UserID
  //  association [1] to I_BusinessUserBasic as _Receiptcreated  on $projection.receiptcreat = _Receiptcreated.UserID
{
  key     case opd_rcpt.ZpatientId
        when ''
        then ' '
        else opd_rcpt.ZpatientId
        end                                                                                       as ZPatientId,
  key     opd_rcpt.patientname,
          @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EITHER', element: 'value_low' }}]
          @Consumption.filter: {  multipleSelections: true}
  key     opd_rcpt.billtype,
  key     opd_rcpt.BillNo,
  key     _opdbill.payer,
  key     _opdbill.payeruhid,
          //  key     _opdbill._rcpt.slno                  as slno,
          @UI.selectionField: [{ position: 1 }]
          @EndUserText.label: 'Current Date'
  key     case opd_rcpt.transactiondate
  when ''
  then tstmp_to_dats( opd_rcpt.rcptdatetime, $session.user_timezone , $session.client, 'NULL')
  else  cast( opd_rcpt.transactiondate as abap.dats)
  end                                                                                             as Currentdate, // transactiondate,
  key     case opd_rcpt.Rcptno
          when ''
          then ' '
          else concat ( opd_rcpt.rcptitm , concat('RCPT', opd_rcpt.Rcptno) )
          end                                                                                     as Rcptno,
  key     opd_rcpt.rcptitm,
  key     case opd_rcpt.rfndno
          when ''
          then ' '
          else concat ('R',opd_rcpt.rfndno)
          end                                                                                     as rfndno,
  key     opd_rcpt.ZpaymntMode,
  key     pat_reg.zloc_detl,
          _opdbill.payername                                                                      as payername,
          //          _opdbill._rcpt.zcreatedby            as receiptcreatedby,
          //          _Receiptcreated.PersonFullName       as receiptcreatedby,
          @EndUserText.label: 'Receipt Date'
          tstmp_to_dats( opd_rcpt.rcptdatetime, $session.user_timezone , $session.client, 'NULL') as recdate,
          @EndUserText.label: 'Receipt Time'
          tstmp_to_tims( opd_rcpt.rcptdatetime, $session.user_timezone , $session.client, 'NULL') as rectime,
          @EndUserText.label: 'Bill Date'
          opd_rcpt.billdate,
          @Semantics.amount.currencyCode : 'cuky'
          opd_rcpt.BillAmt,
          @Semantics.amount.currencyCode : 'cuky'
          opd_rcpt.CancelAmt,
          @EndUserText.label: 'Receipt Date'
          opd_rcpt.rcptDate,
          @Semantics.amount.currencyCode : 'cuky'
          opd_rcpt.RCPTAmt,
          @Semantics.amount.currencyCode : 'cuky'
          opd_rcpt.dueamt,
          opd_rcpt.ZdocNo,
          opd_rcpt.ReceiptZchngdby,
          @EndUserText.label: 'Refund Date'
          opd_rcpt.rfnddate,
          @Semantics.amount.currencyCode : 'cuky'
          opd_rcpt.refundamt,
          opd_rcpt.cuky,
          opd_rcpt.RefundZchngdby,
          opd_rcpt.patientname                                                                    as payment_done,
          _RefundZchngdby.PersonFullName                                                          as refundcreatedby,
          _ReceiptZchngdby.PersonFullName                                                         as receiptchangedby,
          _RefundZchngdby,
          _ReceiptZchngdby
          //          _Receiptcreated
}
