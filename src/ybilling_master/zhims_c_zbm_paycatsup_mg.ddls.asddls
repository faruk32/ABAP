@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZBM_PAYCATSUP_MG'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZBM_PAYCATSUP_MG as projection on ZHIMS_I_ZBM_PAYCATSUP_MG
{
    key Payercat,
    key Payer,
    key Itemno,
    @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_SER_MAT', entity.element: 'ProductGroup' }]
    @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Matgroup,
    Zday,
    Limit,
    Zcreatedby,
    Zcreatedat,
    Zchngdby,
    Zlcllastchanged,
    Zlastchanged,
    /* Associations */
    _header :  redirected to parent ZHIMS_C_ZBM_PAYCATSUP
}
