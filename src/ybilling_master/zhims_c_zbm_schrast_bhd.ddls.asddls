@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZBM_SCHRAST_BHD'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZBM_SCHRAST_BHD  as projection on ZHIMS_I_ZBM_SCHRAST_BHD
{
    key Schemerttyp,
    key Payercat,
    
    key Itemno,
   @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZI_ZBILL_HEAD_TY', entity.element: 'Billhead' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Payer,
    Billhead,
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
    _header : redirected to parent ZHIMS_C_ZBM_SCHRAST
}
