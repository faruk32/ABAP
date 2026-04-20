@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZBM_PAYCATLIM_HD'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true

define root view entity ZHIMS_C_ZBM_PAYCATLIM_HD
  provider contract transactional_query
   as projection on ZHIMS_I_ZBM_PAYCATLIM_HD
{
         @Consumption.valueHelpDefinition: [{ entity.name: 'ZI_PAYER_RATE_HD', entity.element: 'payer' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    key Payercat,
     @ObjectModel.text.element: [ 'Payer' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZI_PAYER_RATE_HD', entity.element: 'name' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    key Payer,
    @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
//      @Consumption.valueHelpDefinition: [{ entity.name: 'ZI_ADMITTED_IN', entity.element: 'Admittedin' }]
//      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Admittedin,
    Fromdt,
    Todt,
     @Semantics.user.createdBy: true
    Zcreatedby,
    @Semantics.systemDateTime.createdAt: true
    Zcreatedat,
    @Semantics.user.lastChangedBy: true
    Zchngdby,
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    Zlcllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    Zlastchanged,
    /* Associations */
        _child : redirected to composition child ZHIMS_C_ZBM_PAYCATLIM_I
}
