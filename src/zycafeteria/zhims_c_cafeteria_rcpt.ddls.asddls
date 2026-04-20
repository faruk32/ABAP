@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for CAFETERIA RECEIPT'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_CAFETERIA_RCPT
  as projection on ZHIMS_I_CAFETERIA_RCPT
{
  key Cupon,
  key Itemno,
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_PAYMENT_MODE_CAFETERIA', element: 'text'}
                ,useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      Paymentmode,
      Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      Payamount,
      Docno,
      Rcptdate,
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
      /* Associations */
      _hd : redirected to parent ZHIMS_C_CAFETERIA_HD
}
