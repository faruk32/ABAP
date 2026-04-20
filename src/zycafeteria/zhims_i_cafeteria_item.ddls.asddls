@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for CAFETERIA ITEM'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_CAFETERIA_ITEM
  as select from zcafe_item
  association to parent ZHIMS_I_CAFETERIA_HD as _hd on $projection.Cupon = _hd.Cupon
{
  key cupon           as Cupon,
  key itemno          as Itemno,
      systime         as Systime,
      productname     as Productname,
      unitfield       as Unitfield,
      @Semantics.quantity.unitOfMeasure: 'Unitfield'
      qty             as Qty,
      @Consumption.valueHelpDefinition: [ {
      entity.name: 'I_CurrencyStdVH',
      entity.element: 'Currency',
      useForValidation: true
      } ]
      cukyfield       as Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      rate            as Rate,
      disc            as Disc,
      @Semantics.amount.currencyCode: 'Cukyfield'
      price           as Price,
      @Semantics.user.createdBy: true
      zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat      as Zcreatedat,
      @Semantics.user.localInstanceLastChangedBy: true
      zchangedby      as Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged,
      _hd
}
