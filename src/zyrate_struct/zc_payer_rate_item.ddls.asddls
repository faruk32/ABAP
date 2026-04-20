@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View for payer wise service rate- Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZC_PAYER_RATE_ITEM
  as projection on ZI_PAYER_RATE_ITEM

{
  key        payer,
  key        uhid,
  key        matnr,
  key        slno,
             @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_USR_LOCATION', element: 'value_low' },useForValidation: true}]
             @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
             @EndUserText.label: 'Location'
             location,
             matdesc,
             matgrp,
             form,
             //         @Consumption.valueHelpDefinition: [{ entity:{ name:'I_Currency' , element: 'Currency'}}]
             //         @Consumption.filter.defaultValue: 'INR'

             //      @Semantics.currencyCode: true
             cuky_field,
             //      @Consumption.filter.defaultValue: 'INR'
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
             /* Associations */
             _parent : redirected to parent ZC_PAYER_RATE_HD
}
