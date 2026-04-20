@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PROJECTION VIEW SPECIALIZATIONTEXT'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_SPECIALIZATIONTEXT
  provider contract transactional_query as projection on ZI_SPECIALIZATIONTEXT
{
@Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EXT_HOS_DOC', element: 'DoctorType' }}]
    key Type,
    key Description,
    materialno
}
