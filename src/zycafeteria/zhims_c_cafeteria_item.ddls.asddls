@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for CAFETERIA ITEM'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_CAFETERIA_ITEM
  as projection on ZHIMS_I_CAFETERIA_ITEM
{
  key Cupon,
  key Itemno,
      Systime,
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_CAFETERIA_MENU', element: 'Productname'},
            additionalBinding: [

        { localElement: 'Rate', element: 'Rate', usage: #RESULT }
            ],useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      Productname,
      Unitfield,
      @Semantics.quantity.unitOfMeasure: 'Unitfield'
      Qty,
      Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      Rate,
      Disc,
      @Semantics.amount.currencyCode: 'Cukyfield'
      Price,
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
