@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'HSN Code'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity zhims_i_hsn_code
  as select from zhsn
{
  key matnr,
  key hsn,
      cury_field,
      @Semantics.amount.currencyCode : 'cury_field'
      cgst,
      @Semantics.amount.currencyCode : 'cury_field'
      sgst,
      tax_code,
      zlcllastchanged,
      zlastchanged

}
