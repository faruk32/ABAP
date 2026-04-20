@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View: IPD Report Delivery'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'ServiceReqNo' ]
@Search.searchable: true
define root view entity ZHIMS_C_ZIPD_RDEL
  provider contract transactional_query
  as projection on ZHIMS_I_ZIPD_RDEL
{
  key ServiceReqNo,
  key ItemNo,
      @ObjectModel.text.element: [ 'ServiceReqNo' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
//      @Consumption.valueHelpDefinition: [{ entity.name: 'ZHIMS_C_PATIENT_REG', entity.element: 'ZpatientId' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}      
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'Zvh_ipd_adm', element: 'text'},
      distinctValues: true
      }]    
      IpdAddmission,
      Investigation,
      ServiceReqDate,
      Delivered,
      DeliveryDate,
      DeliveryTime,
      Zlcllastchanged,
      Zlastchanged
}
