@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for payer wise ser rate- Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_PAYER_RATE_ITEM
  as select from zpayer_rate_itm
  association to parent ZI_PAYER_RATE_HD as _parent on  $projection.payer = _parent.payer
                                                    and $projection.uhid  = _parent.uhid

{
  key    payer,
  key    uhid,
  key    matnr,
  key    slno,
         location,
         matdesc,
         matgrp,
         form,
         cuky_field,
         @Semantics.amount.currencyCode: 'cuky_field'
         rate,
         @Semantics.amount.currencyCode: 'cuky_field'
         rate1,
         @Semantics.amount.currencyCode: 'cuky_field'
         rate2,
         @Semantics.amount.currencyCode: 'cuky_field'
         rate3,
         @Semantics.amount.currencyCode: 'cuky_field'
         rate4,
         @Semantics.amount.currencyCode: 'cuky_field'
         rate5,
         @Semantics.amount.currencyCode: 'cuky_field'
         rate6,
         @Semantics.amount.currencyCode: 'cuky_field'
         rate7,
         @Semantics.amount.currencyCode: 'cuky_field'
         rate8,
         @Semantics.amount.currencyCode: 'cuky_field'
         geisorate,
         @Semantics.amount.currencyCode: 'cuky_field'
         pvtisorate,
         @Semantics.amount.currencyCode: 'cuky_field'
         nursrate,
         @Semantics.amount.currencyCode: 'cuky_field'
         paedwrdrate,
         @Semantics.amount.currencyCode: 'cuky_field'
         picurate,
         @Semantics.amount.currencyCode: 'cuky_field'
         nicurate,
         @Semantics.amount.currencyCode: 'cuky_field'
         iculrate,
         @Semantics.amount.currencyCode: 'cuky_field'
         burnrate,
         gedis,
         icudis,
         exedis,
         doudis,
         sindis,
         suidis,
         isodis,
         outdis,
         geisodis,
         pvtisodis,
         nursdis,
         paedwrddis,
         picudis,
         nicurdis,
         iculdis,
         burndis,
         validfo,
         validto,
         _parent
}
