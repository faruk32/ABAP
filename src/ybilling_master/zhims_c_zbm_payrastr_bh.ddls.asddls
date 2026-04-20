@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZBM_PAYRASTR_BH'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZBM_PAYRASTR_BH as projection on ZHIMS_I_ZBM_PAYRASTR_BH
{
    key Payer,
    key Itemno,
    @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZC_ZBILL_HEAD_TY', entity.element: 'Billhead' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Billhead,
    @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZC_DEPT_TY', entity.element: 'Dept' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Dept,
    Zincrement,
    Incrounded,
    @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_ROUNDED_TY', element: 'text'},
      distinctValues: true
      }]
    Incroundedtyp,
    Disc,
    Discrounded,
    @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_ROUNDED_TY', element: 'text'},
      distinctValues: true
      }]
    Discroundedtyp,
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
