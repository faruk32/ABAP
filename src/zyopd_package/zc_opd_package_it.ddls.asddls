@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'projection view for OPD PACKAGE ITEM'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_OPD_PACKAGE_IT
  as projection on ZI_OPD_PACKAGE_IT
{
  key      Material,
  key      location,
  key      Itmno,
           @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OPD_SERVICE_PACK', element: 'Material' },
               additionalBinding: [
               {localElement: 'Componentdes', element: 'MaterialDescription', usage: #FILTER_AND_RESULT}

               ], useForValidation: true}]
           @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key      Component,

           Componentdes,
           UnitField,
           @Semantics.quantity.unitOfMeasure: 'UnitField'
           Qty,
           Nature,
           Validfrom,
           Validto,
           @UI.multiLineText: true
           Remarks,
           zlcllastchanged,
           zlastchanged,
           /* Associations */
           _header : redirected to parent ZC_OPD_PACKAGE_HD
}
