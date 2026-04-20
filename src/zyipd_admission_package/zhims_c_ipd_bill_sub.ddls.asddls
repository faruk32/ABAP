@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Prijection view for IPD Bill Sub header'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZHIMS_C_IPD_BILL_SUB
  as projection on ZHIMS_I_IPD_BILL_SUB
{
 key zuuid,
key adm_id,
      @Search.defaultSearchElement: true
  key patient_id,
  key admpack,
  key item_no,
//      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_FBILL_HEAD', element: 'Subbillhead' }, useForValidation: true}]
      @Consumption.valueHelpDefinition: [{entity: { name: 'YVH_IPD_SUB_BILL_HEAD', element: 'Subbillhead' }, 
      useForValidation: true, distinctValues: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      bill_subhead,
      cuky_field,
    @Semantics.amount.currencyCode: 'cuky_field'
    @UI.hidden: true
    limit,
      @UI.hidden: true
      zlcllastchanged,
      @UI.hidden: true
      zlastchanged,
      /* Associations */
      _hdr : redirected to parent ZHIMS_C_IPD_ADM_PKG_HDR
}
