@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZCONFIG_LOGIN'
}
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZHIMS_C_CONFIG_LOGIN
  provider contract transactional_query
  as projection on ZHIMS_I_CONFIG_LOGIN
{
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_USER', element: 'UserID'},
      additionalBinding: [
       { localElement: 'Name', element: 'PersonFullName', usage: #RESULT }],
                 distinctValues: true, useForValidation: true }]
      @Consumption.filter:{multipleSelections: false}
  key UserID,
      Name,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_USR_LOCATION', element: 'value_low' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Location,
      PMSUsername,
      PMSPassword,
      PCSUsername,
      PCSPassword,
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
      Zlastchanged
}
