@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for PKG Details'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZHIMS_C_IPD_POBILLADM_PKG_DT
  as projection on ZHIMS_I_IPD_POBILLADM_PKG_DT
{
  key zuuid,
  key adm_id,
      @Search.defaultSearchElement: true
  key patient_id,
  key admpack,
  key item_no,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'YVH_IPD_BILL_HEAD', element: 'text'},
      distinctValues: true, useForValidation: true
       }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      bill_head,
      @UI.hidden: true
      first_day,
      @UI.hidden: true
      last_day,
      cuky_field,
      @Semantics.amount.currencyCode: 'cuky_field'
      @UI.hidden: true
      limit,
      zlcllastchanged,
      zlastchanged,
      _hdr  : redirected to parent ZHIMS_C_IPD_POBILLADM_PKG_HDR,
      _root : redirected to ZHIMS_C_IPD_POBILL_HD_PACKAGE
}
