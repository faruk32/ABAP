@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for CAFETERIA HEADER'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_CAFETERIA_HD
  provider contract transactional_query
  as projection on ZHIMS_I_CAFETERIA_HD
{
  key Cupon,
      Systemdate,
      Systemtime,
      Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      Totalamount,
      @Semantics.amount.currencyCode: 'Cukyfield'
      grossamount,
      @Semantics.amount.currencyCode: 'Cukyfield'
      rcptamount,
      @Semantics.amount.currencyCode: 'Cukyfield'
      discount,
      @Semantics.largeObject:{ mimeType: 'mtype', fileName: 'filename',
        contentDispositionPreference: #INLINE }
      attachment,
      @Semantics.mimeType: true
      mtype,
      filename,
      @Semantics: {
       user.createdBy: true
      }
      Zcreatedby,
      @Semantics: {
        systemDateTime.createdAt: true
      }
      Zcreatedat,
      @Semantics: {
        user.localInstanceLastChangedBy: true
      }
      Zchangedby,
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      Zlcllastchanged,
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      Zlastchanged,
      _item : redirected to composition child ZHIMS_C_CAFETERIA_ITEM,
      _rcpt : redirected to composition child ZHIMS_C_CAFETERIA_RCPT
}
