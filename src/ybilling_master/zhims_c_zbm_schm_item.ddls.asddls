@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZBM_SCHM_ITEM'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZBM_SCHM_ITEM as projection on ZHIMS_I_ZBM_SCHM_ITEM
{
    key Scheme,
    key Itemno,
    @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZC_RATETY', entity.element: 'Ratety' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Ratetyp,
    Zcreatedby,
    Zcreatedat,
    Zchngdby,
    Zlcllastchanged,
    Zlastchanged,
    /* Associations */
    _parent : redirected to parent ZHIMS_C_ZBM_SCHM
}
