@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZBM_SCHM'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_ZBM_SCHM
  provider contract transactional_query as projection on ZHIMS_I_ZBM_SCHM
{
   @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZC_SCHEME_RTTYP', entity.element: 'Scheme' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    key Scheme,
    @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZC_ZAPPLICABILITY', entity.element: 'Applicable' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Applicabile,
    @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZC_CARD_ASSIGN', entity.element: 'card_type' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Card,
    Fromdt,
    Todt,
    Zcreatedby,
    Zcreatedat,
    Zchngdby,
    Zlcllastchanged,
    Zlastchanged,
    /* Associations */
    _child : redirected to composition child ZHIMS_C_ZBM_SCHM_ITEM
}
