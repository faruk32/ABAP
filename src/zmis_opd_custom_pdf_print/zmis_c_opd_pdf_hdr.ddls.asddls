@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD MIS for Receipt & Refund (PDF)'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZMIS_C_OPD_PDF_HDR
  provider contract transactional_query
  as projection on ZMIS_I_OPD_PDF_HDR
{
  key OpdBill,
      MisFrmDate,
      MisToDate,
      Zuser,
      CrTmstmp,
      Rcptno,
      MisFrmTime,
      MisToTime,
      @Semantics.amount.currencyCode: 'cuky'
      TotAmt,
      Cuky,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename', contentDispositionPreference: #INLINE }
      Attachment,
      Filename,
      @Semantics.mimeType: true
      Mimetype,
      Zcreatedby,
      Zcreatedat,
      Zchngdby,
      Zlcllastchanged,
      Zlastchanged,
      system_client,
      system_user,
      system_language,
      /* Associations */
                  _rcpt_item : redirected to composition child ZMIS_C_OPD_PDF_RCPT_ITM,
                  _rfnd_item : redirected to composition child ZMIS_C_OPD_PDF_RFND_ITM
}
//where
//  Zuser = system_user
