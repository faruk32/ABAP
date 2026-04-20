@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZBM_PAYRASTR_BSH'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZBM_PAYRASTR_BSH as projection on ZHIMS_I_ZBM_PAYRASTR_BSH
{
    key Payer,
    key Itemno,
    @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZC_ZBILL_HEAD_TY', entity.element: 'Billsubhead' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Billsubhead,
    CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    Sarvicechrg,
    Service,
    Zcreatedby,
    Zcreatedat,
    Zchngdby,
    Zlcllastchanged,
    Zlastchanged,
    /* Associations */
    _header : redirected to parent ZHIMS_C_ZBM_PAYRASTR
}
