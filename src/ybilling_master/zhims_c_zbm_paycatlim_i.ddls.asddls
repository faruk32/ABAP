@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZBM_PAYCATLIM_I'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZBM_PAYCATLIM_I
   as projection on ZHIMS_I_ZBM_PAYCATLIM_I
{
    key Payercat,
    key Payer,
    key Itemno,
     @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZC_ZBILL_HEAD_TY', entity.element: 'Billhead' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Billhead,
    Zday,
    Limit,
    Zcreatedby,
    Zcreatedat,
    Zchngdby,
    Zlcllastchanged,
    Zlastchanged,
    /* Associations */
    _parent : redirected to parent ZHIMS_C_ZBM_PAYCATLIM_HD
}
