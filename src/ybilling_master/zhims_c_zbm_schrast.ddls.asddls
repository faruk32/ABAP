@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZBM_SCHRAST'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_ZBM_SCHRAST
 provider contract transactional_query as projection on ZHIMS_I_ZBM_SCHRAST
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZI_SCH_RATE_TYPE', entity.element: 'Schemerttyp' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    key Schemerttyp,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'payer' },
      additionalBinding: [
      {localElement: 'Payer', element: 'name', usage: #FILTER}
      ], useForValidation: true}]
    key Payercat,
    @ObjectModel.text.element: [ 'Payer' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
     @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'name' },
      additionalBinding: [
      {localElement: 'Payercat', element: 'payer', usage: #FILTER}
      ], useForValidation: true}]
    Payer,
    CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    Servcharg,
    Fromdt,
    Todt,
    Zcreatedby,
    Zcreatedat,
    Zchngdby,
    Zlcllastchanged,
    Zlastchanged,
//    /* Associations */
    _bhditm : redirected to composition child ZHIMS_C_ZBM_SCHRAST_BHD ,
    _sditm : redirected to composition child ZHIMS_C_ZBM_SCHRAST_SD
}
