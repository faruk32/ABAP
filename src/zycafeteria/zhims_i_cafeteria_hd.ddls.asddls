@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for CAFETERIA HEADER'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_CAFETERIA_HD
  as select from zcafe_hd
  composition [*] of ZHIMS_I_CAFETERIA_ITEM as _item
  composition [*] of ZHIMS_I_CAFETERIA_RCPT as _rcpt
{
  key cupon           as Cupon,
      systemdate      as Systemdate,
      systemtime      as Systemtime,
      @Consumption.valueHelpDefinition: [ {
      entity.name: 'I_CurrencyStdVH',
      entity.element: 'Currency',
      useForValidation: true
      } ]
      cuky_field      as Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      totalamount     as Totalamount,
      @Semantics.amount.currencyCode: 'Cukyfield'
      grossamount,
      @Semantics.amount.currencyCode: 'Cukyfield'
      rcptamount,
      @Semantics.amount.currencyCode: 'Cukyfield'
      discount,
      attachment,
      mtype,
      filename,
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
      _item, // Make association public
      _rcpt
}
