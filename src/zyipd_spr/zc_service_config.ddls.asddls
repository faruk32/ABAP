@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View: TMG: IPD SPR | Service Type Tagging'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_SERVICE_CONFIG
  provider contract transactional_query
  as projection on ZI_SERVICE_CONFIG
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_SER_IPD', entity.element: 'Material',useForValidation: true ,
      additionalBinding: [
      //                                 {localElement: 'Payer', element: 'payer', usage: #FILTER},
                                {localElement: 'MaterialDescription', element: 'MaterialDescription', usage: #RESULT},
                                {localElement: 'MaterialGroup', element: 'ProductGroup', usage: #RESULT}
      ]
      }
      ]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key Material,
      MaterialDescription,

      //      @UI.hidden: true
      MaterialGroup,

      @Consumption.valueHelpDefinition: 
      [{
              entity: { name: 'ZI_SERVICE_TYPE_VH', element: 'ServiceType' } ,
              additionalBinding: [{ localElement: 'ServiceTypeDescription', element: 'Description', usage: #RESULT }]
          }]
      ServiceType,
      ServiceTypeDescription,

      @UI.hidden: true
      CreatedBy,
      @UI.hidden: true
      CreatedAt,
      @UI.hidden: true
      LastChangedBy,
      @UI.hidden: true
      LocalLastChangedAt,
      @UI.hidden: true
      LastChangedAt
}
