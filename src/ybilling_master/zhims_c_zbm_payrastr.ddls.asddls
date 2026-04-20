@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZBM_PAYRASTR'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_ZBM_PAYRASTR
  provider contract transactional_query as projection on ZHIMS_I_ZBM_PAYRASTR
{
      
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZI_PAYER_RATE_HD', entity.element: 'uhid' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    key Payer,
    @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_TPA_COR', entity.element: 'Customer' }]
    @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Tpacor,
     @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZC_RATETY', entity.element: 'Ratety' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Ratetyp,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZC_RATE', entity.element: 'Rate' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Rate,
    CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    Servcharg,
    Service,
    Fromdt,
    Todt,
    Zcreatedby,
    Zcreatedat,
    Zchngdby,
    Zlcllastchanged,
    Zlastchanged,
    /* Associations */
    _bhitm : redirected to composition child ZHIMS_C_ZBM_PAYRASTR_BH ,
    _bshitm : redirected to composition child ZHIMS_C_ZBM_PAYRASTR_BSH ,
    _sditm : redirected to composition child ZHIMS_C_ZBM_PAYRASTR_SD
}
