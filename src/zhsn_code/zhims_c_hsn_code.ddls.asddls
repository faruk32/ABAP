@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'HSN Code'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity zhims_c_hsn_code
  provider contract transactional_query
  as projection on zhims_i_hsn_code

{
  key matnr,
      @EndUserText.label: 'HSN Code'
  key hsn,
      cury_field,
      @Semantics.amount.currencyCode : 'cury_field'
      cgst,
      @Semantics.amount.currencyCode : 'cury_field'
      sgst,
      @EndUserText.label: 'Tax Code'
      tax_code,
      zlcllastchanged,
      zlastchanged

}
