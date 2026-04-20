@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'test'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.semanticKey: [ 'ZpatientId','patientname', 'customertype', 'BillNo','Rcptno','rfndno' ]
@Metadata.allowExtensions: true
define view entity ZMIS_PHAR_RCPT_WITH_PARAM

  as select distinct from ZTF_PHAR_RCPT //( transactiondate : $parameters.P_TRXN_DATE )
  association [1] to ZHIMS_I_PHAR_BILL       as _pharbill        on  $projection.BillNo = _pharbill.ZpharBillNo
  association [1] to ZVH_TOTAL_REFUND_AMOUNT as _refund          on  $projection.BillNo = _refund.zrfndBillNo
                                                                 and $projection.rfndno = _refund.zrefund

  association [1] to I_BusinessUserBasic     as _RefundZchngdby  on  $projection.RefundZchngdby = _RefundZchngdby.UserID
  association [1] to I_BusinessUserBasic     as _ReceiptZchngdby on  $projection.ReceiptZchngdby = _ReceiptZchngdby.UserID
{
  key     case ZpatientId
          when ''
          then ' '
          else ZpatientId
          end                                  as ZPatientId, //5
  key     patientname, //6
          @Consumption.valueHelpDefinition: [{ entity.name: 'zvh_cust_status', entity.element: 'value_low', distinctValues: true }]
          @EndUserText.label: 'Customer Status'
  key     customertype,
  key     BillNo, //3.
          @UI.selectionField: [{ position: 1 }]
          @EndUserText.label: 'Date'
  key     case transactiondate  
  when '' 
  then tstmp_to_dats( receiptcreatedat, $session.user_timezone , $session.client, 'NULL')
  else  cast( transactiondate as abap.dats)
  end
   as Currentdate, // transactiondate,
  key     case Rcptno
          when ''
          then ' '
          else Rcptno
          end                                  as Rcptno, // 1.
  key     rcptitm,
  key     rfndno,

  key     ZpaymntMode, //8
          _pharbill.Payername                  as Payername, //7
          billdate, //4.
          @Semantics.amount.currencyCode : 'cuky'
          BillAmt,

          rcptDate, //2.
          @Semantics.amount.currencyCode : 'cuky'
          RCPTAmt, //10
          @Semantics.amount.currencyCode : 'cuky'
          dueamt,
          ZdocNo, //9
          ReceiptZchngdby,
          rfnddate,
          @Semantics.amount.currencyCode : 'cuky'
          round( _refund.refundamount  , 0 )   as refundamt,
          cuky,
          RefundZchngdby,
          _RefundZchngdby.PersonFullName       as refundcreatedby,
          _ReceiptZchngdby.PersonFullName      as receiptchangedby,
          _RefundZchngdby,
          _ReceiptZchngdby,
          _pharbill,
          _refund
}
