@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'projection view for Pharmacy Receipt MIS'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define root view entity ZMIS_PHAR_RCPT_C
  provider contract transactional_query
  as projection on ZMIS_PHAR_RCPT
{
  key    BillNo,
  key    ZpatientId,
  key    Rcptno,
  key    ItemNo,
  key    rcptDate,

         zrfndBillNo,


         rfndno,
         rfnddate,
         billdate,
         @Consumption.valueHelpDefinition: [{ entity.name: 'zvh_cust_status', entity.element: 'value_low', distinctValues: true }]

         @EndUserText.label: 'Customer Status'
         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Search.ranking: #HIGH
         customertype,
         patientname,
         ZpaymntMode,
         ZdocNo,
         Age,
         Gender,
         @Semantics.amount.currencyCode: 'Cuky'
         zamt,
         @Semantics.amount.currencyCode: 'Cuky'
         BillAmt,
         @Semantics.amount.currencyCode: 'Cuky'
         totalRcpt,
         @Semantics.amount.currencyCode: 'Cuky'
         Dueonbill,
         @Semantics.amount.currencyCode: 'Cuky'
         refundamt,

         Cuky,
         Zcreatedby,
         createdby,
         Zcreatedat,
         Zchngdby,
         changedby,
         Zlcllastchanged,
         Zlastchanged,
         /* Associations */
         _BILL,
         _pat,
         _rcpt_itm,
         _rfnd

}
