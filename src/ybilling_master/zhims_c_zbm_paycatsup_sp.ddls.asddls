@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZBM_PAYCATSUP_SP'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZBM_PAYCATSUP_SP as projection on ZHIMS_I_ZBM_PAYCATSUP_SP
{
    key Payercat,
    key Payer,
    key Itemno,
     @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SER_MAT', element: 'MaterialDescription' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Sarvicepack,
    Zday,
    Limit,
    Zcreatedby,
    Zcreatedat,
    Zchngdby,
    Zlcllastchanged,
    Zlastchanged,
    /* Associations */
    _header : redirected to parent ZHIMS_C_ZBM_PAYCATSUP
}
