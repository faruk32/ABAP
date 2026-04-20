@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consume Phar Config'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZAPI_C_PHARCONF
  provider contract transactional_query
  as projection on ZAPI_I_PHARCONF
{
    key Zuid,
    @Consumption.valueHelpDefinition: [{entity: { name: 'zapi_v_pharctype', element: 'text' },useForValidation: true}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Type,
    @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_phar_drug', element: 'Material' },
      additionalBinding: [{ localElement: 'Drugdes', element: 'Description', usage: #RESULT  } ] }]
    Drugbatch,
    Drugdes,
    Zlcllastchanged,
    Zlastchanged
}
