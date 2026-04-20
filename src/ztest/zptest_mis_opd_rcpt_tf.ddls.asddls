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
define root view entity ZPTEST_MIS_OPD_RCPT_TF
  as select from ZTF_OPD_RCPT
  association [1] to ZHIMS_I_OPD_BILL    as _opdbill         on $projection.BillNo = _opdbill.opd_bill
  association [1] to I_BusinessUserBasic as _RefundZchngdby  on $projection.RefundZchngdby = _RefundZchngdby.UserID
  association [1] to I_BusinessUserBasic as _ReceiptZchngdby on $projection.ReceiptZchngdby = _ReceiptZchngdby.UserID
  //  association [1] to I_BusinessUserBasic as _Receiptcreated  on $projection.receiptcreat = _Receiptcreated.UserID
{
  key     case ZpatientId
        when ''
        then ' '
        else ZpatientId
        end                                    as ZPatientId,
  key     patientname,
          @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EITHER', element: 'value_low' }}]
          @Consumption.filter: {  multipleSelections: true}
  key     billtype,
  key     BillNo,
  key     _opdbill.payer,
  key     _opdbill.payeruhid,
          //  key     _opdbill._rcpt.slno                  as slno,
          @UI.selectionField: [{ position: 1 }]
          @EndUserText.label: 'Date'
  key     cast ( transactiondate as abap.dats) as Currentdate, // transactiondate,
  key     case Rcptno
          when ''
          then ' '
          else concat ( rcptitm , concat('RCPT', Rcptno) )
          end                                  as Rcptno,
  key     rcptitm,
  key     case rfndno
          when ''
          then ' '
          else concat ('R',rfndno)
          end                                  as rfndno,
  key     ZpaymntMode,
          _opdbill.payername                   as payername,
          //          _opdbill._rcpt.zcreatedby            as receiptcreatedby,
          //          _Receiptcreated.PersonFullName       as receiptcreatedby,
          rcptdatetime                         as recdatetime,
          billdate,
          @Semantics.amount.currencyCode : 'cuky'
          BillAmt,
          @Semantics.amount.currencyCode : 'cuky'
          CancelAmt,
          rcptDate,
          @Semantics.amount.currencyCode : 'cuky'
          RCPTAmt,
          @Semantics.amount.currencyCode : 'cuky'
          dueamt,
          ZdocNo,
          ReceiptZchngdby,
          rfnddate,
          @Semantics.amount.currencyCode : 'cuky'
          refundamt,
          cuky,
          RefundZchngdby,
          patientname                          as payment_done,
          _RefundZchngdby.PersonFullName       as refundcreatedby,
          _ReceiptZchngdby.PersonFullName      as receiptchangedby,
          _RefundZchngdby,
          _ReceiptZchngdby
          //          _Receiptcreated
}
