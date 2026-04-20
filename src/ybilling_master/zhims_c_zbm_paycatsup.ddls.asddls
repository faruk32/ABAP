@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZBM_PAYCATSUP'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

@Search.searchable: true
define root view entity ZHIMS_C_ZBM_PAYCATSUP

  provider contract transactional_query as projection on ZHIMS_I_ZBM_PAYCATSUP
{
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'payer' },
      additionalBinding: [
      {localElement: 'Payer', element: 'name', usage: #FILTER}
      ], useForValidation: true}]
    key Payercat,

     @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'name' },
      additionalBinding: [
      {localElement: 'Payercat', element: 'payer', usage: #FILTER}
      ], useForValidation: true}]
    key Payer,
     @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZI_ADMITTED_IN', entity.element: 'Admittedin' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Admittedin,
    Fromdt,
    Todt,
    Zcreatedby,
    Zcreatedat,
    Zchngdby,
    Zlcllastchanged,
    Zlastchanged,
    /* Associations */
    _mgitm : redirected to composition child ZHIMS_C_ZBM_PAYCATSUP_MG,
     _spitm : redirected to composition child ZHIMS_C_ZBM_PAYCATSUP_SP,
    _ptitm : redirected to composition child ZHIMS_C_ZBM_PAYCATSUP_PT
   
}
