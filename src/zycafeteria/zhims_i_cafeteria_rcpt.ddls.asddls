@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for CAFETERIA RECEIPT'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_I_CAFETERIA_RCPT
  as select from zcafe_rcpt
  association to parent ZHIMS_I_CAFETERIA_HD as _hd on $projection.Cupon = _hd.Cupon
{
  key cupon           as Cupon,
  key itemno          as Itemno,
      paymentmode     as Paymentmode,
      @Consumption.valueHelpDefinition: [ {
       entity.name: 'I_CurrencyStdVH',
       entity.element: 'Currency',
       useForValidation: true
       } ]
      cukyfield       as Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      payamount       as Payamount,
      docno           as Docno,
      rcptdate        as Rcptdate,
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
