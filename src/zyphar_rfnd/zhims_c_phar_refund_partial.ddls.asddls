@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PROJECTION View for ZPHRFND_PARTIAL'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_PHAR_REFUND_PARTIAL
  as projection on ZHIMS_I_PHAR_REFUND_PARTIAL
{
  key Itemno,
  key Zrefund,
  key Zrfndbillno,
      Zpatientid,
      @Semantics.amount.currencyCode: 'cuky'
      Amount,
      Drug,
      Drugdes,
      Batch,
      Expdate,
      @Semantics.amount.currencyCode: 'cuky'
      Zrate,
      Unitfield,
      @Semantics.quantity.unitOfMeasure: 'UnitField'
      Rfndqty,
      Disc,
      Cuky,
      Stdrefundno,
      Hiderefund,
      Refundststus,
      Refunddate,
      @Semantics.user.createdBy: true
      Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
      @Semantics.user.lastChangedBy: true
      Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged,
      @Search.defaultSearchElement: true
      _phar_rfnd_hdr : redirected to parent ZHIMS_C_ZPHAR_RFND_PRJ
}
