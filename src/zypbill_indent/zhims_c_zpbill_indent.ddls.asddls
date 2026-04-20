@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZPBILL_INDENT'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_ZPBILL_INDENT
  provider contract transactional_query as projection on ZHIMS_I_ZPBILL_INDENT
{
    key Patientid,
    key Provbill,
    Indentno,
    Zdate,
    Effecdate,
    Effectime,
    Patname,
     @Consumption.valueHelpDefinition: [{ entity.name: 'zvh_cust_status', entity.element: 'text' }]
     @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Custsta,
    Bedno,
    Refedoc,
    Hospdoc,
    @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_BILL_SETTLE', entity.element: 'text' }]
     @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Billsettle,
     @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_BASEDON', entity.element: 'text' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Basedon,
    CukyField,
    @Semantics.amount.currencyCode: 'CukyField'
    Zgrossamt,
    @Semantics.amount.currencyCode: 'CukyField'
    Discamt,
    @Semantics.amount.currencyCode: 'CukyField'
    Netamt,
    Zlcllastchanged,
    Zlastchanged,
    _child : redirected to composition child ZHIMS_C_ZPBILL_INDENT_I
}
