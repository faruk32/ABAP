@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS for IPD Refund'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZMIS_IPD_RFND
  as select from ZHIMS_I_ZIPD_RFND
  association [*] to ZHIMS_I_IPD_RCPT_HD as _rcpt      on $projection.Billno = _rcpt.Receiptid
  association [*] to ZHIMS_I_IPD_ADM     as _adm       on $projection.AdmId = _adm.adm_id
  association [1] to I_BusinessUserBasic as _createdby on $projection.Zcreatedby = _createdby.UserID

{
  key Billno,
  key RefundNo,
      RefundDate,
      Patientname,
      AdmId,
      @UI.hidden: true
      BedId,
      _adm.payeruhid,
      _adm.payer,
      @Consumption.valueHelpDefinition: [
      { entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
      _adm.location,
      @UI.hidden: true
      _rcpt.Receiptid,
      _rcpt.Paymenttype,
      @Semantics.amount.currencyCode: 'cuky'
      Amount,
      PaymentMode,
      Remarks,
      Cuky,
      _createdby.PersonFullName as Createdby,
      Zcreatedby,
      Zchngdby,
      @UI.hidden: true
      Zlcllastchanged,
      @UI.hidden: true
      Zlastchanged,
      _rcpt,
      _adm,
      _createdby
}
