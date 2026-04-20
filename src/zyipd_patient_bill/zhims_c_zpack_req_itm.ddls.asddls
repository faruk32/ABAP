@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View: IPD FBill: Srv Pkg Dtls'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZPACK_REQ_ITM
  as projection on ZHIMS_I_ZPACK_REQ_ITM
{
  key PatientId,
  key IpdBill,
  key ItmNo,
      ServiceReq,
      Zcreatedby,
      Zchngdby,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _FBILL_HDR : redirected to parent ZHIMS_C_ZIPD_FBILL_HDR
}
