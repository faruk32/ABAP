 @AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View: Pharmacy Advance Refund'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZPHAR_ADVRFND
  as select from zphar_advrfnd
  //composition of target_data_source_name as _association_name
   association [*] to I_CurrencyText as _Currency
    on $projection.Cuky = _Currency.Currency
{
  key zpatient_id     as ZpatientId,
  key zadv_rfnd_no    as ZadvRfndNo,
      zpatient_name   as ZpatientName,
      zdate           as Zdate,
      ztime           as Ztime,
      @Semantics.amount.currencyCode: 'Cuky'
      net_amount      as NetAmount,
      cuky            as Cuky,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged,
      //    _association_name // Make association public
      _Currency 
}
