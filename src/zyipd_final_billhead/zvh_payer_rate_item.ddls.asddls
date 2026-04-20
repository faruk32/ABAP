@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH for payer rate item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define view entity ZVH_PAYER_RATE_ITEM
  as select from ZI_PAYER_RATE_ITEM as payer
  
  inner join   ZC_Userlocation     as uloc    on uloc.user_cb           = $session.user
                                                and(
                                                  (
                                                    uloc.Location         = payer.location
                                                  )
                                                  or(
                                                    uloc.Location         = ''
                                                    and payer.location = 'KOLKATA'
                                                    or payer.location  = 'SILIGURI'
                                                  )
                                                )
//  association [1] to I_Product as _deletation on $projection.matnr = _deletation.Product
  //  association [1] to ZI_PAYER_RATE_HD as _head on $projection.payer = _head.payer
{
      //      @Consumption.filter.mandatory: true
      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZVH_PAYER_DROPDOWN', element: 'Payer' }, distinctValues: true }]
      @Consumption.filter.multipleSelections: false
      @Consumption.filter.selectionType: #SINGLE
  key payer.payer,
      @EndUserText.label: 'Payer Id'
  key payer.uhid,
      @UI.hidden: true
  key payer.matnr,
      @UI.hidden: true
      payer.slno,
      //      _head.name as pname,
      //_parent.uhid as PayerUihd,
      @EndUserText.label:'Material Description'
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH

      payer.location,
      payer.matdesc,
      payer.matgrp,
      @UI.hidden: true
      payer.form,
      @UI.hidden: true
      @UI.lineItem: [{importance: #LOW}]
      payer.cuky_field,
      @UI.hidden: true
      @Semantics.amount.currencyCode: 'cuky_field'
      payer.rate
//      @UI.hidden: true
//       _deletation.IsMarkedForDeletion as deletflag,
//      _parent
//      _deletation
      //      @Semantics.amount.currencyCode: 'cuky_field'
      //     rate1,
      //     @Semantics.amount.currencyCode: 'cuky_field'
      //     rate2,
      //     @Semantics.amount.currencyCode: 'cuky_field'
      //     rate3,
      //     @Semantics.amount.currencyCode: 'cuky_field'
      //     rate4,
      //     @Semantics.amount.currencyCode: 'cuky_field'
      //     rate5,
      //     @Semantics.amount.currencyCode: 'cuky_field'
      //     rate6,
      //     @Semantics.amount.currencyCode: 'cuky_field'
      //     rate7,
      //     @Semantics.amount.currencyCode: 'cuky_field'
      //     rate8
      /* Associations */
      //      _parent,
      

}
//   where _deletation.IsMarkedForDeletion != 'X'
