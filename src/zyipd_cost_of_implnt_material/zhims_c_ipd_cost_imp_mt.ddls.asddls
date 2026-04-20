@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZIPD_COST_IMP_MT'
}
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZHIMS_C_IPD_COST_IMP_MT
  provider contract transactional_query
  as projection on ZHIMS_I_IPD_COST_IMP_MT

{
      @Consumption.valueHelpDefinition: [{ entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
  key Location,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_SER_IPD', entity.element: 'Material',useForValidation: true ,
      additionalBinding: [

                                {localElement: 'Sarvpackage', element: 'MaterialDescription', usage: #RESULT},
                                {localElement: 'Matgrp', element: 'ProductGroup', usage: #RESULT} ]
      } ]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key Matnr,
      Sarvpackage,
      Matgrp,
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
      Zchngdby,
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      Zlcllastchanged,
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      Zlastchanged
}
