@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection for Diet Assignment Header'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_DIET_ASGMT_HDR
  provider contract transactional_query
  as projection on ZHIMS_I_DIET_ASGMT
{
      @Search.defaultSearchElement: true
      @Consumption.valueHelpDefinition: [{ entity:{name : 'ZHIMS_C_PATIENT_REG', element: 'customerid'}}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key patient_id, //UHID
      @Consumption.valueHelpDefinition: [{ entity:{name : 'ZHIMS_C_IPD_ADM', element: 'adm_id'}}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key ipd_id,
      //    key asgmt_id,
      diag,
      remark,
      /* Associations */
      _item : redirected to composition child zhims_c_diet_asgmt_item
}
