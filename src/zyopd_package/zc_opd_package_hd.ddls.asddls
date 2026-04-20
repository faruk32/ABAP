@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'projection view for OPD PACKAGE'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_OPD_PACKAGE_HD
  provider contract transactional_query
  as projection on ZI_OPD_PACKAGE_HD
{

  key material,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_USR_LOCATION', element: 'value_low' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key location,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_opd_service', element: 'MaterialDescription' },
          additionalBinding: [
          {localElement: 'material', element: 'Material', usage: #RESULT}
          ], useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      materialdes,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_TYPEOFOPD', element: 'value_low' }, useForValidation: true}]
      department,

      docfee_appl,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      _item : redirected to composition child ZC_OPD_PACKAGE_IT
}
