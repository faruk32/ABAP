@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZBM_PHARAPP'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_ZBM_PHARAPP
  provider contract transactional_query
  as projection on ZHIMS_I_ZBM_PHARAPP
{
         //      @Search.defaultSearchElement: true
         //      @Search.fuzzinessThreshold: 0.7
         //      @Search.ranking: #HIGH
         //      @Consumption.valueHelpDefinition: [{ entity:{
         //        name: 'ZVH_PHAR_MAT', element: 'Product'},
         //        distinctValues: true
         //        }]
  key    Material,
         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Search.ranking: #HIGH
         @Consumption.valueHelpDefinition: [{ entity.name: 'ZI_PAYER_RATE_HD', entity.element: 'payer',
         additionalBinding: [{ localElement: 'Payer', element: 'uhid', usage:#RESULT },
                             { localElement: 'Payername', element: 'name', usage:#RESULT }] }]
         @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
         @UI.hidden: true
  key    Payercat,
         @ObjectModel.text.element: [ 'Payername' ]
         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Search.ranking: #HIGH
         @UI.hidden: true
  key    Payer,
         @Consumption.valueHelpDefinition: [{ entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
         @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
         @UI.selectionField: [{ position: 100 }]
         @EndUserText.label: 'Location'
  key    Location,
         @Consumption.valueHelpDefinition: [{ entity.name: 'ZI_PAYER_RATE_HD', entity.element: 'name',
                additionalBinding: [{ localElement: 'Payer', element: 'uhid', usage:#RESULT },
                                    { localElement: 'Payercat', element: 'payer', usage:#RESULT }
                                    ], useForValidation: true }]
         @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
         @ObjectModel.text.element: [ 'Payercat' ]
         Payername,
         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Search.ranking: #HIGH
         @Consumption.valueHelpDefinition: [{ entity.name: 'ZC_RATE', entity.element: 'Rate' }]
         @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
         @UI.hidden: true
         Rate,

         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Search.ranking: #HIGH
         @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_approved_consum', element: 'value_low'}, useForValidation: true,
           distinctValues: true
           }]
         Approved,
         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Search.ranking: #HIGH
         Fromdt,
         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Search.ranking: #HIGH
         Todt,
         Zcreatedby,
         Zcreatedat,
         Zchngdby,
         Zlcllastchanged,
         Zlastchanged
}
